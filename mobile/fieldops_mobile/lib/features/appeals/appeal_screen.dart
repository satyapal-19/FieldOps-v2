import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/api_failure.dart';
import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/outbox/outbox_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';
import 'appeal_rules.dart';

/// "It did not work": a worker the app could not check in or out asks the
/// supervisor to correct the day. Opened from the failed step, with the reason
/// filled in. Without a network it waits in the outbox and sends itself.
class AppealScreen extends StatefulWidget {
  final ApiFailure failure;
  final bool checkOut;

  /// IST date of the shift (a night shift's check-out belongs to yesterday).
  final String date;

  const AppealScreen({super.key, required this.failure, required this.checkOut, required this.date});

  @override
  State<AppealScreen> createState() => _AppealScreenState();
}

enum _Sent { now, later }

class _AppealScreenState extends State<AppealScreen> {
  final _more = TextEditingController();
  final _uuid = const Uuid().v4();
  final _at = DateTime.now();
  late CreateRegularizationDtoReasonTypeEnum _reason = AppealRules.reasonFor(widget.failure.code);
  bool _sending = false;
  _Sent? _sent;

  @override
  void dispose() {
    _more.dispose();
    super.dispose();
  }

  /// What went wrong, as the worker saw it, for the supervisor who decides.
  String get _whatHappened =>
      '${DateFormat('HH:mm').format(_at)} ${(widget.checkOut ? 'check_out' : 'check_in').tr}: '
      '${ErrorMessages.text(widget.failure.code, AuthController.lang)}';

  Future<void> _submit() async {
    if (_sending) return;
    setState(() => _sending = true);
    final more = _more.text.trim();
    final dto = CreateRegularizationDto((b) => b
      ..clientUuid = _uuid
      ..attendanceDate = widget.date
      ..reasonType = _reason
      ..explanation = more.isEmpty ? _whatHappened : '$_whatHappened\n$more');
    try {
      await Get.find<ApiService>().leave.leaveControllerRequestRegularization(createRegularizationDto: dto);
      _sent = _Sent.now;
    } catch (e) {
      if (ApiFailure.from(e).isRetryable) {
        // Same client UUID: if the first try did arrive, this one changes nothing.
        await Get.find<OutboxService>().addAppeal(dto);
        _sent = _Sent.later;
      } else {
        Notify.failure(e);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('appeal_title'.tr)),
      body: SafeArea(
        child: sent == null
            ? _form()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(sent == _Sent.now ? Icons.check_circle : Icons.cloud_upload_outlined,
                        size: 72, color: AppColors.success),
                    const SizedBox(height: 16),
                    Text((sent == _Sent.now ? 'appeal_sent' : 'appeal_saved').tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text('appeal_next'.tr, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    FilledButton(onPressed: () => Get.back<void>(), child: Text('close'.tr)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _form() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('appeal_intro'.tr),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.error_outline, color: AppColors.error),
              title: Text(_whatHappened),
              subtitle: Text('${'date'.tr}: ${widget.date}'),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<CreateRegularizationDtoReasonTypeEnum>(
            initialValue: _reason,
            isExpanded: true,
            decoration: InputDecoration(labelText: 'correction_reason'.tr),
            items: CreateRegularizationDtoReasonTypeEnum.values
                .map((r) => DropdownMenuItem(value: r, child: Text('fix_${r.name}'.tr)))
                .toList(),
            onChanged: (r) => setState(() => _reason = r ?? _reason),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _more,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(labelText: 'appeal_more'.tr),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _sending ? null : _submit,
            child: _sending
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('appeal_send'.tr),
          ),
        ],
      );
}
