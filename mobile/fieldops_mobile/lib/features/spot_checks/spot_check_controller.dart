import 'dart:async';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/routes/app_routes.dart';
import '../../core/ui/notify.dart';
import '../attendance/controllers/attendance_controller.dart';
import '../attendance/screens/checkin_flow_screen.dart';
import 'spot_call.dart';
import 'spot_check_alert_screen.dart';

/// Raises the full-screen alert for a spot check. The server decides who is
/// checked and when; it reaches the phone in two ways:
///  - a push rings the phone like a call, also when the app is closed ([SpotCall]);
///  - while the app is open it also asks every minute, so nothing depends on push.
class SpotCheckController extends GetxController with WidgetsBindingObserver {
  static const pollEvery = Duration(seconds: 60);

  /// After a snooze the phone stays quiet until this much time is left.
  static const ringAgainBefore = Duration(minutes: 10);

  final SpotCall call;
  SpotCheckController({SpotCall? call}) : call = call ?? AndroidSpotCall();

  ApiService get _api => Get.find<ApiService>();
  AuthController get _auth => Get.find<AuthController>();
  AttendanceController get _attendance => Get.find<AttendanceController>();

  Timer? _timer;
  bool _alertOpen = false;

  /// The alert itself is on screen (not yet the answer flow).
  bool _alertShown = false;
  String? _registeredFor;
  String? _token;

  /// A ringing check is being opened: the app lock must not put its own
  /// prompt on top. The answer needs the worker's face anyway.
  bool get callOpen => _callOpen;
  bool _callOpen = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    call.onCall = _open;
    // Only signed-in people poll; signing out stops the timer.
    ever(_auth.profile, (_) => _signedInChanged());
    _signedInChanged();
    _openPending();
  }

  void _signedInChanged() {
    if (_auth.staffId == null) {
      _timer?.cancel();
      _timer = null;
      _registeredFor = null;
    } else {
      _timer ??= Timer.periodic(pollEvery, (_) => check());
      _register();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    call.onCall = null;
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Also tries again after a failed registration, and follows a new language.
    _register();
    check();
  }

  // ── Push ───────────────────────────────────────────────────

  Future<void> _register() async {
    final staffId = _auth.staffId;
    if (staffId == null) return;
    try {
      final token = await call.register();
      if (token == null || (token == _token && _registeredFor == staffId)) return;
      await _api.client.getNotificationsApi().notificationsControllerRegister(
            pushTokenDto: PushTokenDto((b) => b
              ..token = token
              ..platform = PushTokenDtoPlatformEnum.ANDROID),
          );
      _token = token;
      _registeredFor = staffId;
    } catch (e) {
      debugPrint('Push registration: $e');
    }
  }

  /// Before sign-out: the next person on this phone must not get these checks.
  Future<void> forgetPhone() async {
    final token = _token;
    _token = null;
    _registeredFor = null;
    try {
      if (token != null && _auth.staffId != null) {
        await _api.client.getNotificationsApi().notificationsControllerRemove(
              removePushTokenDto: RemovePushTokenDto((b) => b..token = token),
            );
      }
    } catch (e) {
      debugPrint('Push removal: $e');
    }
    await _quietly(call.silence);
    await _quietly(call.unregister);
  }

  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Spot call: $e');
    }
  }

  // ── The alert ──────────────────────────────────────────────

  Future<void> _openPending() async {
    try {
      final pending = await call.takePending();
      if (pending != null) await _open(pending);
    } catch (e) {
      debugPrint('Spot call: $e');
    }
  }

  /// The worker tapped the ringing alert, or it rang while the app is open.
  Future<void> _open(SpotCallOpened opened) async {
    _callOpen = true;
    try {
      // A cold start first restores the session and leaves the splash screen.
      for (var i = 0; i < 100 && !_ready; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (_auth.staffId == null) return _quietly(call.silence);
      await check(opened: opened);
    } finally {
      _callOpen = false;
    }
  }

  bool get _ready =>
      Get.key.currentState != null &&
      Get.currentRoute.isNotEmpty &&
      Get.currentRoute != AppRoutes.splash &&
      (_auth.staffId != null || Get.currentRoute == AppRoutes.otpLogin);

  bool get _onDuty => _auth.staffId != null && !_auth.isOfficeStaff && !_auth.isAdmin && _attendance.isCheckedIn;

  /// When a snoozed check should ring again.
  static DateTime ringAgainAt(SpotCheckDto check) => check.dueAt!.subtract(ringAgainBefore);

  static bool isQuiet(SpotCheckDto check, DateTime now) =>
      check.snoozed && check.dueAt != null && now.isBefore(ringAgainAt(check));

  Future<void> check({SpotCallOpened? opened}) async {
    if (_alertShown && opened?.answer == true) {
      // Answer tapped on the notification while the alert is already on screen.
      Get.back<SpotChoice>(result: SpotChoice.answer);
      return;
    }
    // The server only rings people on duty, so a call needs no second opinion.
    if (_alertOpen || (opened == null && !_onDuty)) return;
    _alertOpen = true;
    try {
      final waiting = (await _api.spotChecks.spotChecksControllerMine()).data!.toList();
      final now = DateTime.now().toUtc();
      final current = waiting.firstWhereOrNull((c) => c.id == opened?.id) ??
          waiting.firstWhereOrNull((c) => !isQuiet(c, now));
      if (current == null) {
        // Answered, cancelled or too late: nothing left to ring for.
        if (opened != null) await _quietly(call.silence);
        return;
      }
      SpotChoice? choice = SpotChoice.answer;
      if (opened?.answer != true) {
        _alertShown = true;
        choice = await Get.to<SpotChoice>(() => SpotCheckAlertScreen(check: current), fullscreenDialog: true);
        _alertShown = false;
      }
      if (choice == SpotChoice.snoozed) {
        final due = current.dueAt!.add(const Duration(minutes: 10));
        await _quietly(() => call.ringAgain(current.id, due.subtract(ringAgainBefore), due));
      }
      if (choice == SpotChoice.answer) {
        // The ringing stops; the lock screen stays away until the check is done.
        await _quietly(call.silence);
        await Get.to<void>(() => CheckInFlowScreen(spotCheck: current));
      }
      await _quietly(call.silence);
    } catch (e) {
      // A missed poll is harmless: the next one tries again. A call is not.
      debugPrint('Spot check: $e');
      if (opened != null) Notify.failure(e);
    } finally {
      _alertOpen = false;
      _alertShown = false;
      if (opened != null) await _quietly(call.done);
    }
  }
}
