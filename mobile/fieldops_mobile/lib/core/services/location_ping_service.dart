import 'dart:async';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:workmanager/workmanager.dart';

import '../api/api_service.dart';
import '../outbox/outbox_service.dart';
import '../outbox/sqlite_outbox_store.dart';
import 'gps_accuracy.dart';

const _pingTask = 'smkmc_location_ping';
const _syncTask = 'smkmc_outbox_sync';

/// Set while a shift is checked in (field or office): pings are sent only then.
const _trackingKey = 'tracking_active';

/// Milliseconds since the epoch after which nothing is recorded, checked out or not.
const _untilKey = 'tracking_until';

/// Location is recorded only during a checked-in shift and never past its end
/// (the privacy notice promises it). An unknown end counts as over.
bool trackingAllowed({required bool active, required int? untilMs, required DateTime now}) =>
    active && untilMs != null && now.millisecondsSinceEpoch < untilMs;

bool _allowedBy(SharedPreferences prefs) => trackingAllowed(
      active: prefs.getBool(_trackingKey) ?? false,
      untilMs: prefs.getInt(_untilKey),
      now: DateTime.now(),
    );

/// Workmanager entry point. Runs in its own isolate, so it builds its own
/// API client and opens the same SQLite outbox.
@pragma('vm:entry-point')
void workmanagerCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      if (!Get.isRegistered<ApiService>()) Get.put(ApiService(), permanent: true);
      final outbox = OutboxService(await SqliteOutboxStore.open());
      if (taskName == _pingTask) {
        final prefs = await SharedPreferences.getInstance();
        // The app may have changed it since this isolate last read it.
        await prefs.reload();
        if (_allowedBy(prefs)) {
          await LocationPingService.recordPing(outbox);
        } else {
          await Workmanager().cancelByUniqueName(_pingTask);
        }
      }
      await outbox.flush();
    } catch (e) {
      debugPrint('[Workmanager] $taskName: $e');
    }
    return true;
  });
}

/// Breadcrumb pings during a shift (about every 10 minutes) and the
/// tamper watchdog. Pings never decide anything on the phone: the server
/// checks the ward or office geofence and tells the person and their seniors when they leave.
class LocationPingService {
  static final LocationPingService _instance = LocationPingService._internal();
  factory LocationPingService() => _instance;
  LocationPingService._internal();

  static const interval = Duration(minutes: 10);
  static const _uuid = Uuid();

  /// True while this phone records its location; the app shows it on every screen.
  final tracking = false.obs;

  Timer? _timer;
  StreamSubscription<ServiceStatus>? _gpsStatus;
  DateTime? _gpsOffSince;
  bool _mockReported = false;

  /// Takes one fix and stores it in the outbox (sent now or when online).
  static Future<void> recordPing(OutboxService outbox) async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await outbox.addTamper(_tamper(TamperEventDtoEventTypeEnum.PERMISSION_REVOKED));
      return;
    }
    if (!await Geolocator.isLocationServiceEnabled()) return; // watchdog records it
    final pos = await _accurateFix();
    if (pos == null) {
      debugPrint('[LocationPingService] no fix within ${livePingMaxAccuracyM.round()} m; ping skipped');
      return;
    }
    await outbox.addPing(PingDto((b) => b
      ..clientUuid = _uuid.v4()
      ..latitude = pos.latitude
      ..longitude = pos.longitude
      ..accuracyM = pos.accuracy
      ..isMocked = pos.isMocked
      ..fromOffline = false
      ..recordedAt = pos.timestamp.toUtc()));
  }

  /// A fix within [livePingMaxAccuracyM], or null. A coarse first fix is not recorded: the GPS
  /// keeps looking (it usually sharpens within seconds once it has the satellites) for up to
  /// [livePingSearch]. A coarse location could place someone outside their ward when they are not.
  static Future<Position?> _accurateFix() async {
    final done = Completer<Position?>();
    StreamSubscription<Position>? sub;
    final timer = Timer(livePingSearch, () {
      if (!done.isCompleted) done.complete(null);
    });
    try {
      sub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
      ).listen(
        (pos) {
          if (livePingAccurate(pos.accuracy) && !done.isCompleted) done.complete(pos);
        },
        onError: (Object e) {
          debugPrint('[LocationPingService] fix: $e');
          if (!done.isCompleted) done.complete(null);
        },
      );
      return await done.future;
    } finally {
      timer.cancel();
      await sub?.cancel();
    }
  }

  static TamperEventDto _tamper(
    TamperEventDtoEventTypeEnum type, {
    DateTime? startedAt,
    DateTime? resolvedAt,
    Position? last,
  }) =>
      TamperEventDto((b) => b
        ..clientUuid = _uuid.v4()
        ..eventType = type
        ..startedAt = (startedAt ?? DateTime.now()).toUtc()
        ..resolvedAt = resolvedAt?.toUtc()
        ..lastLatitude = last?.latitude
        ..lastLongitude = last?.longitude
        ..lastAccuracyM = sendableAccuracy(last?.accuracy));

  OutboxService? get _outbox =>
      Get.isRegistered<OutboxService>() ? Get.find<OutboxService>() : null;

  /// After a check-in: ping now, then every 10 minutes, in the
  /// foreground (timer) and background (Workmanager, every 15 minutes).
  /// Nothing is recorded after [until], even when nobody checks out.
  Future<void> startLiveTracking(DateTime until) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_untilKey, until.millisecondsSinceEpoch);
    await prefs.setBool(_trackingKey, true);
    if (!_allowedBy(prefs)) return stopLiveTracking();
    tracking.value = true;
    _mockReported = false;

    await sendLivePing();
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => sendLivePing());
    _watchGps();
    try {
      await Workmanager().registerPeriodicTask(
        _pingTask,
        _pingTask,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.notRequired),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      );
    } catch (e) {
      debugPrint('[LocationPingService] Workmanager register: $e');
    }
  }

  /// Only starts tracking if the stored state says a shift is checked in
  /// (app restarted during a shift).
  Future<void> resumeIfActive(DateTime until) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_trackingKey) ?? false) await startLiveTracking(until);
  }

  /// At app start: show the truth before the server has answered.
  Future<void> restoreIndicator() async {
    try {
      tracking.value = _allowedBy(await SharedPreferences.getInstance());
    } catch (e) {
      debugPrint('[LocationPingService] state: $e');
    }
  }

  /// The shift is over on the server: stop, if this phone still records.
  Future<void> stopIfActive() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_trackingKey) ?? false) await stopLiveTracking();
  }

  Future<void> sendLivePing() async {
    final outbox = _outbox;
    if (outbox == null) return;
    try {
      if (!_allowedBy(await SharedPreferences.getInstance())) {
        await stopLiveTracking();
        return;
      }
      await recordPing(outbox);
      final pos = await Geolocator.getLastKnownPosition();
      if (pos != null && pos.isMocked && !_mockReported) {
        _mockReported = true;
        await outbox.addTamper(_tamper(TamperEventDtoEventTypeEnum.MOCK_LOCATION, last: pos));
      }
    } catch (e) {
      debugPrint('[LocationPingService] ping: $e');
    }
  }

  void _watchGps() {
    _gpsStatus?.cancel();
    try {
      _gpsStatus = Geolocator.getServiceStatusStream().listen((status) async {
        if (status == ServiceStatus.disabled) {
          _gpsOffSince ??= DateTime.now();
          return;
        }
        final since = _gpsOffSince;
        _gpsOffSince = null;
        if (since == null) return;
        await _outbox?.addTamper(_tamper(
          TamperEventDtoEventTypeEnum.GPS_DISABLED,
          startedAt: since,
          resolvedAt: DateTime.now(),
          last: await Geolocator.getLastKnownPosition(),
        ));
        await sendLivePing();
      });
    } catch (e) {
      debugPrint('[LocationPingService] GPS status stream: $e');
    }
  }

  /// At check-out or sign-out.
  Future<void> stopLiveTracking() async {
    tracking.value = false;
    _timer?.cancel();
    _timer = null;
    final since = _gpsOffSince;
    _gpsOffSince = null;
    if (since != null) {
      await _outbox?.addTamper(_tamper(TamperEventDtoEventTypeEnum.GPS_DISABLED,
          startedAt: since, resolvedAt: DateTime.now()));
    }
    await _gpsStatus?.cancel();
    _gpsStatus = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_trackingKey, false);
    await prefs.remove(_untilKey);
    try {
      await Workmanager().cancelByUniqueName(_pingTask);
    } catch (_) {}
  }

  /// Sends whatever is waiting in the outbox every 15 minutes when online.
  Future<void> registerOutboxSync() async {
    try {
      await Workmanager().registerPeriodicTask(
        _syncTask,
        _syncTask,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (_) {}
  }
}
