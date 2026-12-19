import 'dart:async';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/ui/notify.dart';

/// The messages the server keeps for this person, such as "you are outside your
/// work area" and, for seniors, who left theirs. Asked every minute while the app
/// is open, so nothing depends on push; new alerts also show at once on any screen.
class InboxController extends GetxController with WidgetsBindingObserver {
  static const pollEvery = Duration(seconds: 60);

  final items = <NotificationDto>[].obs;
  final unread = 0.obs;

  final _announced = <String>{};
  Timer? _timer;
  Worker? _signedIn;

  AuthController get _auth => Get.find<AuthController>();
  NotificationsApi get _api => Get.find<ApiService>().client.getNotificationsApi();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _signedIn = ever(_auth.profile, (_) => _signedInChanged());
    _signedInChanged();
  }

  @override
  void onClose() {
    _timer?.cancel();
    _signedIn?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  void _signedInChanged() {
    if (_auth.staffId == null) {
      _timer?.cancel();
      _timer = null;
      items.clear();
      unread.value = 0;
      _announced.clear();
    } else if (_timer == null) {
      _timer = Timer.periodic(pollEvery, (_) => load());
      load();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) load();
  }

  Future<void> load() async {
    final staffId = _auth.staffId;
    if (staffId == null) return;
    try {
      final inbox = (await _api.notificationsControllerInbox(limit: 50)).data!;
      if (_auth.staffId != staffId) return; // Signed out meanwhile.
      items.assignAll(inbox.items);
      unread.value = inbox.unreadCount.toInt();
      _announce();
    } catch (e) {
      debugPrint('Inbox: $e'); // The next minute tries again.
    }
  }

  /// Alerts and shift notices (check in, check out, shift changed) pop up on any screen.
  static bool announces(NotificationDto n) =>
      n.kind == NotificationDtoKindEnum.ALERT ||
      (n.kind == NotificationDtoKindEnum.SYSTEM && (n.refType?.startsWith('SHIFT_') ?? false));

  /// Shows the newest unread alert or shift notice that was not shown yet.
  void _announce() {
    final fresh = items.where((n) => n.readAt == null && announces(n) && _announced.add(n.id)).toList();
    if (fresh.isEmpty) return;
    final n = fresh.first;
    n.kind == NotificationDtoKindEnum.ALERT
        ? Notify.alert(titleOf(n), bodyOf(n) ?? '')
        : Notify.info(titleOf(n), bodyOf(n) ?? '');
  }

  Future<void> markAllRead() async {
    if (unread.value == 0) return;
    try {
      await _api.notificationsControllerMarkRead(markReadDto: MarkReadDto((b) => b..all = true));
      unread.value = 0;
    } catch (e) {
      debugPrint('Inbox read: $e');
    }
  }

  static String titleOf(NotificationDto n) => AuthController.lang == 'mr' ? (n.titleMr ?? n.title) : n.title;

  static String? bodyOf(NotificationDto n) => AuthController.lang == 'mr' ? (n.bodyMr ?? n.body) : n.body;
}
