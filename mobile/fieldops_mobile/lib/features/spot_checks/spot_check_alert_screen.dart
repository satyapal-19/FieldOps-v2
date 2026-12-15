import 'dart:async';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';

/// What the worker chose on the alert; null when the time ran out.
enum SpotChoice { answer, snoozed }

/// Full-screen alert for a spot check: a live countdown, answer now, or one
/// 10-minute snooze. It cannot be dismissed with the back button.
class SpotCheckAlertScreen extends StatefulWidget {
  final SpotCheckDto check;
  const SpotCheckAlertScreen({super.key, required this.check});

  @override
  State<SpotCheckAlertScreen> createState() => _SpotCheckAlertScreenState();
}

class _SpotCheckAlertScreenState extends State<SpotCheckAlertScreen> {
  Timer? _tick;
  Duration _left = Duration.zero;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _update();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _update() {
    final due = widget.check.dueAt;
    if (due == null) return;
    final left = due.difference(DateTime.now().toUtc());
    if (!mounted) return;
    setState(() => _left = left.isNegative ? Duration.zero : left);
    if (left.isNegative) _tick?.cancel();
  }

  Future<void> _snooze() async {
    setState(() => _busy = true);
    try {
      await Get.find<ApiService>().spotChecks.spotChecksControllerSnooze(id: widget.check.id);
      Get.back<SpotChoice>(result: SpotChoice.snoozed);
    } catch (e) {
      Notify.failure(e);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _left.inMinutes.toString().padLeft(2, '0');
    final seconds = (_left.inSeconds % 60).toString().padLeft(2, '0');
    final expired = widget.check.dueAt != null && _left == Duration.zero;
    return PopScope(
      canPop: expired,
      child: Scaffold(
        backgroundColor: AppColors.error,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Icon(Icons.notification_important, size: 88, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'spot_check_title'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.check.reason ?? 'spot_check_body'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 28),
                Text(
                  '$minutes:$seconds',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 64,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.error,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  onPressed: _busy || expired
                      ? null
                      : () => Get.back<SpotChoice>(result: SpotChoice.answer),
                  child: Text('spot_check_answer'.tr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 12),
                if (!widget.check.snoozed)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _busy || expired ? null : _snooze,
                    child: Text('spot_check_snooze'.tr),
                  ),
                if (expired) ...[
                  Text(
                    'spot_check_missed'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: () => Get.back<SpotChoice>(),
                    child: Text('close'.tr, style: const TextStyle(color: Colors.white)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
