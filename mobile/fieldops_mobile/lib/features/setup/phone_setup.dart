import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/controllers/auth_controller.dart';

/// Phone makers whose own battery manager stops background work on top of
/// Android's, and where their setting is (shown as the phone's menus name it).
enum PhoneMaker {
  xiaomi('Security > Permissions > Autostart > FieldOps'),
  vivo('i Manager > App manager > Autostart manager > FieldOps'),
  oppo('Settings > Apps > App management > FieldOps > Battery usage > Allow auto launch'),
  samsung('Settings > Battery > Background usage limits > Never sleeping apps > + FieldOps'),
  other('');

  final String path;
  const PhoneMaker(this.path);

  static PhoneMaker of(String? manufacturer) {
    final m = (manufacturer ?? '').toLowerCase();
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) return xiaomi;
    if (m.contains('vivo') || m.contains('iqoo')) return vivo;
    // Realme and OnePlus phones use Oppo's ColorOS menus.
    if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) return oppo;
    if (m.contains('samsung')) return samsung;
    return other;
  }
}

/// What the phone says about itself. A port, so the screen is tested without one.
abstract class PhoneSettings {
  Future<String?> maker();
  Future<bool> batteryUnrestricted();
  Future<bool> locationAlways();

  /// Spot checks can ring: notifications and full-screen alerts are both allowed.
  Future<bool> canRing();
  Future<void> askBattery();
  Future<void> askLocationAlways();
  Future<void> askRing();
  Future<void> openMakerSettings();
}

class AndroidPhoneSettings implements PhoneSettings {
  static const _channel = MethodChannel('com.smkmc.fieldops/phone_setup');

  @override
  Future<String?> maker() => _channel.invokeMethod<String>('maker');

  @override
  Future<bool> batteryUnrestricted() => Permission.ignoreBatteryOptimizations.isGranted;

  @override
  Future<bool> locationAlways() => Permission.locationAlways.isGranted;

  @override
  Future<void> askBattery() async {
    await Permission.ignoreBatteryOptimizations.request();
  }

  /// Android asks in two steps: while using the app first, then always (since
  /// Android 11 on the app's own settings page).
  @override
  Future<void> askLocationAlways() async {
    final inUse = await Permission.locationWhenInUse.request();
    if (!inUse.isGranted) {
      if (inUse.isPermanentlyDenied) await openAppSettings();
      return;
    }
    final always = await Permission.locationAlways.request();
    if (always.isPermanentlyDenied) await openAppSettings();
  }

  @override
  Future<bool> canRing() async =>
      await Permission.notification.isGranted && (await _channel.invokeMethod<bool>('fullScreenAllowed') ?? true);

  /// Notifications first; from Android 14 full-screen alerts have their own page.
  @override
  Future<void> askRing() async {
    final shown = await Permission.notification.request();
    if (!shown.isGranted) {
      if (shown.isPermanentlyDenied) await openAppSettings();
      return;
    }
    if (await _channel.invokeMethod<bool>('fullScreenAllowed') == false) {
      await _channel.invokeMethod<void>('openFullScreenSettings');
    }
  }

  @override
  Future<void> openMakerSettings() => _channel.invokeMethod<void>('openMakerSettings');
}

/// Whether a field worker's phone lets the app work in the background. Without
/// it the phone falls silent mid-shift through no fault of the worker.
class PhoneSetupController extends GetxController with WidgetsBindingObserver {
  static const _makerDoneKey = 'phone_setup_maker_done';

  final PhoneSettings settings;
  PhoneSetupController({PhoneSettings? settings}) : settings = settings ?? AndroidPhoneSettings();

  AuthController get _auth => Get.find<AuthController>();

  final maker = PhoneMaker.other.obs;

  /// Null while unknown (not Android, or the phone would not say): nobody is nagged.
  final Rx<bool?> batteryOk = Rx(null);
  final Rx<bool?> locationOk = Rx(null);
  final Rx<bool?> ringOk = Rx(null);

  /// Apps cannot read the maker's setting, so the worker confirms it.
  final makerDone = false.obs;

  bool get needsMakerStep => maker.value != PhoneMaker.other;

  bool get incomplete =>
      batteryOk.value == false ||
      locationOk.value == false ||
      ringOk.value == false || (needsMakerStep && !makerDone.value);

  /// Everyone who checks in sends their location; administrators do not.
  bool get applies => _auth.staffId != null && !_auth.isAdmin;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Back from a settings page: show what changed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  Future<void> check() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      maker.value = PhoneMaker.of(await settings.maker());
      batteryOk.value = await settings.batteryUnrestricted();
      locationOk.value = await settings.locationAlways();
      ringOk.value = await settings.canRing();
      makerDone.value = (await SharedPreferences.getInstance()).getBool(_makerDoneKey) ?? false;
    } catch (e) {
      debugPrint('Phone setup: $e');
    }
  }

  Future<void> confirmMaker(bool done) async {
    makerDone.value = done;
    await (await SharedPreferences.getInstance()).setBool(_makerDoneKey, done);
  }

  Future<void> run(Future<void> Function() ask) async {
    try {
      await ask();
    } catch (e) {
      debugPrint('Phone setup: $e');
    }
    await check();
  }
}
