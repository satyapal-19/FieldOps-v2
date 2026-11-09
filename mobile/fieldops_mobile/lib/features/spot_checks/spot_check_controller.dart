import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../attendance/controllers/attendance_controller.dart';
import 'spot_check_alert_screen.dart';

/// Polls for spot checks while the app is open and the person is on duty, and
/// raises the full-screen alert. The server decides who is checked and when.
///
/// With push off (the default), a check that arrives while the app is closed
/// is seen the next time it opens; FCM is what wakes a closed app.
class SpotCheckController extends GetxController with WidgetsBindingObserver {
  static const pollEvery = Duration(seconds: 60);

  ApiService get _api => Get.find<ApiService>();
  AuthController get _auth => Get.find<AuthController>();
  AttendanceController get _attendance => Get.find<AttendanceController>();

  Timer? _timer;
  bool _alertOpen = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    // Only signed-in people poll; signing out stops the timer.
    ever(_auth.profile, (_) => _syncTimer());
    _syncTimer();
  }

  void _syncTimer() {
    if (_auth.staffId == null) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(pollEvery, (_) => check());
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  bool get _onDuty => _auth.staffId != null && !_auth.isOfficeStaff && !_auth.isAdmin && _attendance.isCheckedIn;

  Future<void> check() async {
    if (_alertOpen || !_onDuty) return;
    try {
      final waiting = (await _api.spotChecks.spotChecksControllerMine()).data!;
      if (waiting.isEmpty || _alertOpen) return;
      _alertOpen = true;
      await Get.to<void>(() => SpotCheckAlertScreen(check: waiting.first), fullscreenDialog: true);
    } catch (e) {
      // A missed poll is harmless: the next one tries again.
      debugPrint('Spot check poll: $e');
    } finally {
      _alertOpen = false;
    }
  }
}
