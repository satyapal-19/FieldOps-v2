import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import 'phone_setup.dart';

/// Settings that keep the app alive during a shift, each with its state.
class PhoneSetupScreen extends StatefulWidget {
  const PhoneSetupScreen({super.key});

  @override
  State<PhoneSetupScreen> createState() => _PhoneSetupScreenState();
}

class _PhoneSetupScreenState extends State<PhoneSetupScreen> {
  final _setup = Get.find<PhoneSetupController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setup.check());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('setup_title'.tr)),
      body: SafeArea(
        child: Obx(() {
          final s = _setup;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('setup_intro'.tr),
              const SizedBox(height: 16),
              _Step(
                done: s.locationOk.value ?? false,
                title: 'setup_location'.tr,
                body: 'setup_location_help'.tr,
                action: 'setup_open'.tr,
                onAction: () => s.run(s.settings.askLocationAlways),
              ),
              _Step(
                done: s.batteryOk.value ?? false,
                title: 'setup_battery'.tr,
                body: 'setup_battery_help'.tr,
                action: 'setup_open'.tr,
                onAction: () => s.run(s.settings.askBattery),
              ),
              _Step(
                done: s.ringOk.value ?? false,
                title: 'setup_ring'.tr,
                body: 'setup_ring_help'.tr,
                action: 'setup_open'.tr,
                onAction: () => s.run(s.settings.askRing),
              ),
              if (s.needsMakerStep)
                _Step(
                  done: s.makerDone.value,
                  title: 'setup_maker'.tr,
                  body: '${'setup_maker_help'.tr}\n${s.maker.value.path}',
                  action: 'setup_open'.tr,
                  onAction: () => s.run(s.settings.openMakerSettings),
                  confirm: s.confirmMaker,
                ),
              const SizedBox(height: 8),
              Text('setup_recents'.tr, style: const TextStyle(color: AppColors.subtle)),
              if (!s.incomplete) ...[
                const SizedBox(height: 20),
                Row(children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 8),
                  Expanded(child: Text('setup_done'.tr, style: const TextStyle(fontWeight: FontWeight.w700))),
                ]),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final bool done;
  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;

  /// For a setting the app cannot read: the worker ticks it.
  final ValueChanged<bool>? confirm;

  const _Step({
    required this.done,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    this.confirm,
  });

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? AppColors.success : AppColors.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(body),
            if (!done || confirm != null) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: onAction,
                child: Text(action),
              ),
            ],
            if (confirm != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: done,
                onChanged: (v) => confirm!(v ?? false),
                title: Text('setup_confirm'.tr),
              ),
          ]),
        ),
      );
}
