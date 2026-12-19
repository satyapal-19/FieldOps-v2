import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// What the worker did on the ringing alert: opened it, or tapped Answer.
typedef SpotCallOpened = ({String id, bool answer});

/// The part of a spot check that rings while the app is closed (SpotCall.kt).
/// A port, so the controller is tested without a phone.
abstract class SpotCall {
  /// Called when a check rings or is opened while the app runs.
  set onCall(void Function(SpotCallOpened call)? handler);

  /// Keeps the alert's texts in the worker's language, then gives this phone's
  /// push token. Null when the build has no Firebase settings or Google is unreachable.
  Future<String?> register();

  /// This phone stops receiving checks (sign-out).
  Future<void> unregister();

  /// The alert that started the app, once.
  Future<SpotCallOpened?> takePending();

  /// Stops the ringing.
  Future<void> silence();

  /// The check is dealt with: the lock screen covers the app again.
  Future<void> done();

  /// Rings again after a snooze, until [until].
  Future<void> ringAgain(String id, DateTime at, DateTime until);
}

class AndroidSpotCall implements SpotCall {
  static const _channel = MethodChannel('com.smkmc.fieldops/spot_call');

  @override
  set onCall(void Function(SpotCallOpened call)? handler) =>
      _channel.setMethodCallHandler(handler == null
          ? null
          : (call) async {
              final opened = call.method == 'opened' ? _opened(call.arguments) : null;
              if (opened != null) handler(opened);
            });

  static SpotCallOpened? _opened(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    return id is String ? (id: id, answer: raw['action'] == 'answer') : null;
  }

  @override
  Future<String?> register() => _channel.invokeMethod<String>('register', {
        'channel': 'spot_check_title'.tr,
        'title': 'spot_check_title'.tr,
        'body': 'spot_check_body'.tr,
        'answer': 'spot_check_answer'.tr,
        'notice_channel': 'inbox_title'.tr,
        'left_title': 'left_area_title'.tr,
        'left_body': 'left_area_body'.tr,
        'alert_title': 'staff_alert_title'.tr,
        'alert_body': 'staff_alert_body'.tr,
        'shift_in_title': 'shift_in_title'.tr,
        'shift_in_body': 'shift_in_body'.tr,
        'shift_out_title': 'shift_out_title'.tr,
        'shift_out_body': 'shift_out_body'.tr,
        'shift_change_title': 'shift_change_title'.tr,
        'shift_change_body': 'shift_change_body'.tr,
      });

  @override
  Future<void> unregister() => _channel.invokeMethod<void>('unregister');

  @override
  Future<SpotCallOpened?> takePending() async => _opened(await _channel.invokeMethod<Object>('pending'));

  @override
  Future<void> silence() => _channel.invokeMethod<void>('silence');

  @override
  Future<void> done() => _channel.invokeMethod<void>('done');

  @override
  Future<void> ringAgain(String id, DateTime at, DateTime until) => _channel.invokeMethod<void>('ringAt', {
        'id': id,
        'at': at.millisecondsSinceEpoch,
        'forMs': until.difference(at).inMilliseconds,
      });
}
