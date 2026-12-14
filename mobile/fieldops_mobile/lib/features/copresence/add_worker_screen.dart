import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';

/// Checks before sending; each returns a translation key, or null when fine.
/// The server checks everything again.
class WorkerFormRules {
  WorkerFormRules._();

  static String? code(String? v) =>
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9-]{1,19}$').hasMatch((v ?? '').trim()) ? null : 'worker_code_invalid';

  static String? name(String? v) => (v ?? '').trim().length >= 2 ? null : 'worker_name_required';

  static String? phone(String? v) {
    var digits = (v ?? '').replaceAll(RegExp(r'[\s()+-]'), '');
    if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
    if (digits.length == 11 && digits.startsWith('0')) digits = digits.substring(1);
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? null : 'invalid_phone';
  }
}

/// An inspector registers a worker for their own squad. Role, ward and reporting
/// line are set by the server. Returns true to the team screen when one was added.
class AddWorkerScreen extends StatefulWidget {
  const AddWorkerScreen({super.key});

  @override
  State<AddWorkerScreen> createState() => _AddWorkerScreenState();
}

class _AddWorkerScreenState extends State<AddWorkerScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _nameMr = TextEditingController();
  final _phone = TextEditingController();
  late final TextEditingController _department;
  late String _start;
  late String _end;
  bool _sending = false;
  RegisteredWorkerDto? _added;

  @override
  void initState() {
    super.initState();
    // The squad's usual values, ready to be changed.
    final me = Get.find<AuthController>().profile.value;
    _department = TextEditingController(text: me?.department ?? '');
    _start = me?.shiftStart ?? '06:00';
    _end = me?.shiftEnd ?? '14:00';
  }

  @override
  void dispose() {
    for (final c in [_code, _name, _nameMr, _phone, _department]) {
      c.dispose();
    }
    super.dispose();
  }

  static String? _optional(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _pickTime({required bool start}) async {
    final parts = (start ? _start : _end).split(':').map(int.parse).toList();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: parts[0], minute: parts[1]),
    );
    if (picked == null || !mounted) return;
    String two(int v) => v.toString().padLeft(2, '0');
    final text = '${two(picked.hour)}:${two(picked.minute)}';
    setState(() => start ? _start = text : _end = text);
  }

  Future<void> _submit() async {
    if (_sending || !_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      final res = await Get.find<ApiService>().staff.staffAdminControllerRegisterWorker(
            registerWorkerDto: RegisterWorkerDto((b) => b
              ..employeeCode = _code.text.trim()
              ..fullName = _name.text.trim()
              ..fullNameMr = _optional(_nameMr)
              ..phone = _phone.text.trim()
              ..department = _optional(_department)
              ..shiftStart = _start
              ..shiftEnd = _end),
          );
      if (mounted) setState(() => _added = res.data);
    } catch (e) {
      Notify.failure(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _another() => setState(() {
        _added = null;
        for (final c in [_code, _name, _nameMr, _phone]) {
          c.clear();
        }
      });

  @override
  Widget build(BuildContext context) {
    final added = _added;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('add_worker'.tr)),
      body: SafeArea(child: added == null ? _formView() : _addedView(added)),
    );
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    String? Function(String?)? rule,
    TextInputType? keyboard,
    int maxLength = 100,
    String? helper,
    TextCapitalization capitalization = TextCapitalization.words,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboard,
          maxLength: maxLength,
          textCapitalization: capitalization,
          decoration: InputDecoration(
            labelText: label.tr,
            helperText: helper?.tr,
            helperMaxLines: 2,
            counterText: '',
          ),
          validator: rule == null ? null : (v) => rule(v)?.tr,
        ),
      );

  Widget _formView() => Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _text(_code, 'employee_id',
                rule: WorkerFormRules.code, maxLength: 20, capitalization: TextCapitalization.characters),
            _text(_name, 'worker_name_en', rule: WorkerFormRules.name),
            _text(_nameMr, 'worker_name_mr'),
            _text(_phone, 'mobile_number',
                rule: WorkerFormRules.phone,
                keyboard: TextInputType.phone,
                maxLength: 16,
                helper: 'worker_phone_help'),
            _text(_department, 'department_label'),
            Row(children: [
              Expanded(child: _time('shift_start', _start, () => _pickTime(start: true))),
              const SizedBox(width: 12),
              Expanded(child: _time('shift_end', _end, () => _pickTime(start: false))),
            ]),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _sending ? null : _submit,
              child: _sending
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text('add_worker'.tr),
            ),
          ],
        ),
      );

  Widget _time(String label, String value, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: label.tr, suffixIcon: const Icon(Icons.schedule)),
          child: Text(value),
        ),
      );

  Widget _addedView(RegisteredWorkerDto added) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.check_circle, size: 64, color: AppColors.success),
          const SizedBox(height: 12),
          Text('${added.staff.fullName} (${added.staff.employeeCode})',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text((added.placedToday ? 'worker_added_today' : 'worker_added_later').tr, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Text('worker_next_title'.tr, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('1. ${'worker_next_sign_in'.tr}'),
          const SizedBox(height: 6),
          Text('2. ${'worker_next_face'.tr}'),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => Get.back<bool>(result: true),
            child: Text('my_team'.tr),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _another,
            child: Text('add_another_worker'.tr),
          ),
        ],
      );
}
