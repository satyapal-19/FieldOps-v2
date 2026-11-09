import 'dart:async';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';
import 'chat_screen.dart';

/// My conversations: today's squad, ward and city broadcasts, direct messages.
class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  static const refreshEvery = Duration(seconds: 30);

  ApiService get _api => Get.find<ApiService>();
  AuthController get _auth => Get.find<AuthController>();

  List<ConversationDto>? _items;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(refreshEvery, (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = (await _api.chat.chatControllerList()).data!.toList();
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (_items == null) {
        Notify.failure(e);
        if (mounted) setState(() => _items = const []);
      }
    }
  }

  static String titleOf(ConversationDto c) => switch (c.type) {
        ConversationDtoTypeEnum.SQUAD_TEAM => 'chat_squad'.tr,
        ConversationDtoTypeEnum.WARD_BROADCAST => 'chat_ward'.tr,
        ConversationDtoTypeEnum.CITY_BROADCAST => 'chat_city'.tr,
        _ => c.title ?? 'chat_direct'.tr,
      };

  static IconData iconOf(ConversationDto c) => switch (c.type) {
        ConversationDtoTypeEnum.SQUAD_TEAM => Icons.groups,
        ConversationDtoTypeEnum.WARD_BROADCAST || ConversationDtoTypeEnum.CITY_BROADCAST => Icons.campaign,
        _ => Icons.person,
      };

  Future<void> _messageManager() async {
    final manager = _auth.profile.value?.reportsToId;
    if (manager == null) return;
    try {
      final c = (await _api.chat.chatControllerDirect(directDto: DirectDto((b) => b..staffId = manager))).data!;
      await _open(c);
    } catch (e) {
      Notify.failure(e);
    }
  }

  Future<void> _open(ConversationDto c) async {
    await Get.to<void>(() => ChatScreen(conversation: c, title: titleOf(c)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('chat'.tr)),
      floatingActionButton: _auth.profile.value?.reportsToId == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _messageManager,
              icon: const Icon(Icons.edit),
              label: Text('chat_message_manager'.tr),
            ),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(child: Text('chat_empty'.tr))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final c = items[i];
                      return ListTile(
                        tileColor: AppColors.surface,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primarySurface,
                          child: Icon(iconOf(c), color: AppColors.primary),
                        ),
                        title: Text(titleOf(c)),
                        subtitle: c.date == null ? null : Text(c.date!),
                        trailing: c.unread > 0
                            ? CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  '${c.unread}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11),
                                ),
                              )
                            : null,
                        onTap: () => _open(c),
                      );
                    },
                  ),
                ),
    );
  }
}
