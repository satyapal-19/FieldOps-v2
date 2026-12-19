import 'dart:async';
import 'dart:convert';

import 'package:built_collection/built_collection.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/api/api_service.dart';
import '../../../core/controllers/auth_controller.dart';
import '../../../core/services/face_liveness.dart';
import '../../../core/services/location_ping_service.dart';
import '../../privacy/privacy_controller.dart';
import '../attendance_rules.dart';

enum PunchStep { idle, locating, face, sending, done, failed }

/// Today's record and the punch flow: settle GPS, take the server's one-time
/// challenge, ML Kit liveness, send the face crop. The server stamps the time,
/// checks the geofence and matches the face; nothing is decided here.
class AttendanceController extends GetxController {
  static const _uuid = Uuid();
  static const gpsTimeout = Duration(seconds: 45);

  ApiService get _api => Get.find<ApiService>();
  AuthController get _auth => Get.find<AuthController>();

  final isLoading = false.obs;
  final Rx<AttendanceLogDto?> todayLog = Rx(null);
  final Rx<EffectiveShiftDto?> shift = Rx(null);
  final Rx<ApiFailure?> loadFailure = Rx(null);

  // Punch flow
  final step = PunchStep.idle.obs;
  final Rx<Position?> position = Rx(null);
  final accuracyOk = false.obs;
  final Rx<ChallengeDto?> challenge = Rx(null);
  final Rx<ApiFailure?> failure = Rx(null);
  final Rx<PunchResultDto?> result = Rx(null);
  final aadhaarRequired = false.obs;

  /// One per punch attempt, reused on retries so a timeout never punches twice.
  String? _clientUuid;
  StreamSubscription<Position>? _gpsSub;

  /// Punches made here; a record read before one of them is out of date.
  int _punches = 0;

  @override
  void onInit() {
    super.onInit();
    LocationPingService().restoreIndicator();
    loadToday();
  }

  @override
  void onClose() {
    _gpsSub?.cancel();
    super.onClose();
  }

  bool get isCheckedIn => todayLog.value?.checkin != null && todayLog.value?.checkout == null;
  bool get isCheckedOut => todayLog.value?.checkout != null;
  double get accuracyLimit => AttendanceRules.accuracyLimitM(_auth.staffRole);

  String get hoursWorked {
    final log = todayLog.value;
    if (log == null) return '—';
    if (log.workedMinutes != null) return AttendanceRules.hoursLabel(log.workedMinutes!.toInt());
    final inAt = log.checkin?.at;
    if (inAt == null) return '—';
    return AttendanceRules.hoursLabel(DateTime.now().toUtc().difference(inAt).inMinutes);
  }

  // ── Today ──────────────────────────────────────────────────

  Future<void> loadToday() async {
    final staffId = _auth.staffId;
    if (staffId == null) return;
    isLoading.value = true;
    final punchesBefore = _punches;
    var fresh = false;
    final now = DateTime.now().toUtc();
    final today = AttendanceRules.istDate(now);
    final yesterday = AttendanceRules.istYesterday(now);
    try {
      final page = (await _api.attendance.attendanceControllerList(
        from: yesterday,
        to: today,
        staffId: staffId,
        pageSize: 10,
      ))
          .data!;
      final log = AttendanceRules.current<AttendanceLogDto>(
        page.items,
        today: today,
        yesterday: yesterday,
        dateOf: (l) => l.date,
        isOpen: (l) => l.checkin != null && l.checkout == null,
      );
      if (_punches == punchesBefore) {
        todayLog.value = log;
        fresh = true;
      }
      loadFailure.value = null;
    } catch (e) {
      loadFailure.value = ApiFailure.from(e);
    } finally {
      isLoading.value = false;
    }
    try {
      shift.value = (await _api.shifts.shiftsControllerEffective(staffId: staffId, date: today)).data;
    } catch (e) {
      debugPrint('Effective shift: $e');
    }
    if (!fresh || _punches != punchesBefore || _auth.staffId != staffId) return;
    if (isCheckedIn && await _mayTrack()) {
      // App restarted mid-shift: keep the breadcrumbs going.
      await LocationPingService().resumeIfActive(await _trackingUntil(todayLog.value!));
    } else {
      // The shift was closed elsewhere (by the server or an inspector): stop here too.
      await LocationPingService().stopIfActive();
    }
  }

  Future<bool> _mayTrack() async =>
      !_auth.isOfficeStaff || (Get.isRegistered<PrivacyController>() && await Get.find<PrivacyController>().mayTrack());

  /// The end of the shift this record belongs to (a night shift began yesterday).
  Future<DateTime> _trackingUntil(AttendanceLogDto log) async {
    var s = shift.value;
    if (s == null || s.date != log.date || s.staffId != log.staffId) {
      s = null;
      try {
        s = (await _api.shifts.shiftsControllerEffective(staffId: log.staffId, date: log.date)).data;
      } catch (e) {
        debugPrint('Shift of the day: $e');
      }
    }
    return AttendanceRules.trackingUntil(log.checkin!.at, s?.endsAt);
  }

  // ── Punch flow ─────────────────────────────────────────────

  void resetFlow() {
    _gpsSub?.cancel();
    step.value = PunchStep.idle;
    position.value = null;
    accuracyOk.value = false;
    challenge.value = null;
    failure.value = null;
    result.value = null;
    aadhaarRequired.value = false;
    _clientUuid = null;
  }

  /// Step 1: watch GPS until the fix is accurate enough (50 m field, 100 m
  /// office) or [gpsTimeout] passes. The best fix is kept either way; the
  /// punch is only offered once [accuracyOk] is true.
  Future<bool> settleGps() async {
    step.value = PunchStep.locating;
    failure.value = null;
    accuracyOk.value = false;
    if (!await _locationReady()) {
      step.value = PunchStep.failed;
      return false;
    }
    final done = Completer<bool>();
    await _gpsSub?.cancel();
    _gpsSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 0),
    ).listen((p) {
      final best = position.value;
      if (best == null || p.accuracy <= best.accuracy) position.value = p;
      if (p.accuracy <= accuracyLimit && !done.isCompleted) {
        accuracyOk.value = true;
        done.complete(true);
      }
    }, onError: (Object e) {
      if (!done.isCompleted) done.complete(false);
    });
    final ok = await done.future.timeout(gpsTimeout, onTimeout: () => false);
    await _gpsSub?.cancel();
    _gpsSub = null;
    if (!ok) {
      failure.value = const ApiFailure(code: 'LOCATION_TOO_INACCURATE');
      step.value = PunchStep.failed;
    }
    return ok;
  }

  Future<bool> _locationReady() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      failure.value = const ApiFailure(code: ApiCodes.gpsDisabled);
      return false;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      failure.value = const ApiFailure(code: ApiCodes.locationPermission);
      return false;
    }
    return true;
  }

  /// Step 2: the server's capture mode and a one-time challenge (2 minutes).
  /// [staffId] is the team member for a proxy punch.
  Future<List<LivenessAction>?> startChallenge({String? staffId}) async {
    failure.value = null;
    try {
      final options = (await _api.face.faceControllerCaptureOptions()).data!;
      if (options.provider == FaceCaptureOptionsDtoProviderEnum.aadhaar) {
        // UIDAI FaceRD capture is not in this build (decision D4: ready to
        // plug in when SMKC asks).
        aadhaarRequired.value = true;
        step.value = PunchStep.failed;
        return null;
      }
      final c = (await _api.attendance.attendanceControllerChallenge(
        createChallengeDto: CreateChallengeDto((b) => b..staffId = staffId),
      ))
          .data!;
      challenge.value = c;
      _clientUuid = _uuid.v4();
      step.value = PunchStep.face;
      return c.actions.map((a) => livenessActionFromWire(a.name)).whereType<LivenessAction>().toList();
    } catch (e) {
      failure.value = ApiFailure.from(e);
      step.value = PunchStep.failed;
      return null;
    }
  }

  /// Step 3: send the punch with the face crop. Network failures are retried
  /// twice with the same client UUID; the server replays a punch it already
  /// stored instead of creating a second one.
  ///
  /// A proxy punch names the team member and carries the code from their phone.
  Future<bool> submitPunch({
    required bool checkOut,
    required Uint8List faceJpeg,
    String? proxyStaffId,
    String? presenceCode,
  }) async {
    final c = challenge.value;
    final pos = position.value;
    if (c == null || pos == null) return false;
    step.value = PunchStep.sending;
    failure.value = null;
    final dto = CreatePunchDto((b) => b
      ..clientUuid = _clientUuid ??= _uuid.v4()
      ..type = checkOut ? CreatePunchDtoTypeEnum.OUT : CreatePunchDtoTypeEnum.IN
      ..challengeId = c.challengeId
      ..latitude = pos.latitude
      ..longitude = pos.longitude
      ..accuracyM = pos.accuracy
      ..isMocked = pos.isMocked
      ..staffId = proxyStaffId
      ..presenceCode = presenceCode
      ..faceImageBase64 = base64Encode(faceJpeg));

    for (var attempt = 0;; attempt++) {
      try {
        final res = (await _api.attendance.attendanceControllerPunch(createPunchDto: dto)).data!;
        result.value = res;
        step.value = PunchStep.done;
        if (proxyStaffId == null) {
          _punches++;
          todayLog.value = res.attendance;
          await _afterPunch(checkOut);
        }
        return true;
      } catch (e) {
        final f = ApiFailure.from(e);
        if (f.isNetwork && attempt < 2) {
          await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
          continue;
        }
        failure.value = f;
        step.value = PunchStep.failed;
        // The challenge is spent once the server has seen it.
        if (!f.isNetwork) challenge.value = null;
        return false;
      }
    }
  }

  /// Answers a spot check with the same proof as a punch: where you are, a fresh
  /// challenge and your face. The server's answer is the only verdict.
  Future<bool> submitSpotCheck({required String id, required Uint8List faceJpeg}) async {
    final c = challenge.value;
    final pos = position.value;
    if (c == null || pos == null) return false;
    step.value = PunchStep.sending;
    failure.value = null;
    final dto = RespondSpotCheckDto((b) => b
      ..clientUuid = _clientUuid ??= _uuid.v4()
      ..challengeId = c.challengeId
      ..latitude = pos.latitude
      ..longitude = pos.longitude
      ..accuracyM = pos.accuracy
      ..faceImageBase64 = base64Encode(faceJpeg));
    for (var attempt = 0;; attempt++) {
      try {
        await _api.spotChecks.spotChecksControllerRespond(id: id, respondSpotCheckDto: dto);
        step.value = PunchStep.done;
        return true;
      } catch (e) {
        final f = ApiFailure.from(e);
        if (f.isNetwork && attempt < 2) {
          await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
          continue;
        }
        failure.value = f;
        step.value = PunchStep.failed;
        if (!f.isNetwork) challenge.value = null;
        return false;
      }
    }
  }

  Future<void> _afterPunch(bool checkOut) async {
    if (checkOut) {
      await LocationPingService().stopLiveTracking();
    } else if (await _mayTrack()) {
      await LocationPingService().startLiveTracking(await _trackingUntil(todayLog.value!));
    }
  }

  /// Statuses shown as chips (wire names from the API).
  static BuiltSet<AttendanceLogDtoStatusEnum> get presentLike => BuiltSet([
        AttendanceLogDtoStatusEnum.PRESENT,
        AttendanceLogDtoStatusEnum.LATE,
        AttendanceLogDtoStatusEnum.HALF_DAY,
      ]);
}
