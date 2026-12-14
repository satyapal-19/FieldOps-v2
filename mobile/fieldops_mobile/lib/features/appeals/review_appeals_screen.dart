import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';
import 'appeals_controller.dart';

/// A supervisor answers attendance corrections. A rejection needs a reason: the
/// worker loses a day and must know why.
class ReviewAppealsScreen extends StatefulWidget {
  const ReviewAppealsScreen({super.key});

  @override
  State<ReviewAppealsScreen> createState() => _ReviewAppealsScreenState();
}

class _ReviewAppealsScreenState extends State<ReviewAppealsScreen> {
  final _appeals = Get.find<AppealsController>();
  String? _busy;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _appeals.load());
  }

  Future<void> _decide(RegularizationRequestDto r, {required bool approve}) async {
    final note = await Get.dialog<String>(_NoteDialog(approve: approve));
    if (note == null) return;
    setState(() => _busy = r.id);
    try {
      await _appeals.decide(r, approve: approve, note: note.isEmpty ? null : note);
      Notify.ok((approve ? 'request_APPROVED' : 'request_REJECTED').tr);
    } catch (e) {
      Notify.failure(e);
      await _appeals.load();
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('dd MMM HH:mm');
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('appeals_review'.tr)),
      body: Obx(() {
        final items = _appeals.waiting.toList();
        if (items.isEmpty && _appeals.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: _appeals.load,
          child: items.isEmpty
              ? ListView(children: [
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text('appeals_none'.tr, textAlign: TextAlign.center),
                  ),
                ])
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final r = items[i];
                    final busy = _busy != null;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_appeals.names[r.staffId] ?? '…',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${r.attendanceDate} · ${'fix_${r.reasonType.name}'.tr}'),
                          const SizedBox(height: 8),
                          Text(r.explanation),
                          const SizedBox(height: 8),
                          Text(
                            '${(r.isOverdue ? 'appeal_overdue' : 'appeal_due').tr}: ${time.format(r.dueAt.toLocal())}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: r.isOverdue ? AppColors.error : AppColors.subtle,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                                onPressed: busy ? null : () => _decide(r, approve: false),
                                child: Text('appeal_reject'.tr),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: busy ? null : () => _decide(r, approve: true),
                                child: Text('appeal_approve'.tr),
                              ),
                            ),
                          ]),
                        ]),
                      ),
                    );
                  },
                ),
        );
      }),
    );
  }
}

/// Returns the note ('' for none), or null when cancelled.
class _NoteDialog extends StatefulWidget {
  final bool approve;
  const _NoteDialog({required this.approve});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text((widget.approve ? 'appeal_approve' : 'appeal_reject').tr),
        content: TextField(
          controller: _note,
          maxLines: 3,
          maxLength: 500,
          onChanged: (_) => setState(() {}),
          decoration:
              InputDecoration(labelText: (widget.approve ? 'appeal_note_optional' : 'appeal_note_required').tr),
        ),
        actions: [
          TextButton(onPressed: () => Get.back<String>(), child: Text('cancel'.tr)),
          FilledButton(
            onPressed: !widget.approve && _note.text.trim().isEmpty
                ? null
                : () => Get.back<String>(result: _note.text.trim()),
            child: Text((widget.approve ? 'appeal_approve' : 'appeal_reject').tr),
          ),
        ],
      );
}
