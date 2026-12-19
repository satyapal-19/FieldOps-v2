import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import 'inbox_controller.dart';

/// Everything the server sent this person, newest first. Opening it marks all as read.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _inbox = Get.find<InboxController>();

  @override
  void initState() {
    super.initState();
    _inbox.load().then((_) => _inbox.markAllRead());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('inbox_title'.tr)),
        body: RefreshIndicator(
          onRefresh: _inbox.load,
          child: Obx(() => _inbox.items.isEmpty
              ? ListView(children: [
                  Padding(
                    padding: const EdgeInsets.all(48),
                    child: Text('inbox_empty'.tr, textAlign: TextAlign.center),
                  ),
                ])
              : ListView.separated(
                  itemCount: _inbox.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _Message(_inbox.items[i]),
                )),
        ),
      );
}

class _Message extends StatelessWidget {
  final NotificationDto message;
  const _Message(this.message);

  @override
  Widget build(BuildContext context) {
    final body = InboxController.bodyOf(message);
    final alert = message.kind == NotificationDtoKindEnum.ALERT;
    return ListTile(
      leading: Icon(
        alert ? Icons.warning_amber_rounded : Icons.notifications_outlined,
        color: alert ? AppColors.warning : AppColors.primary,
      ),
      title: Text(
        InboxController.titleOf(message),
        style: TextStyle(fontWeight: message.readAt == null ? FontWeight.w700 : FontWeight.w500),
      ),
      subtitle: Text([
        if (body != null && body.isNotEmpty) body,
        DateFormat('dd/MM HH:mm').format(message.createdAt.toLocal()),
      ].join('\n')),
    );
  }
}

/// The bell on the home screen, with the number of unread messages.
class InboxBell extends StatelessWidget {
  const InboxBell({super.key});

  @override
  Widget build(BuildContext context) {
    final inbox = Get.find<InboxController>();
    return Obx(() => IconButton(
          tooltip: 'inbox_title'.tr,
          onPressed: () => Get.to(() => const InboxScreen()),
          icon: Badge(
            isLabelVisible: inbox.unread.value > 0,
            label: Text('${inbox.unread.value}'),
            child: const Icon(Icons.notifications_outlined, color: AppColors.primary),
          ),
        ));
  }
}
