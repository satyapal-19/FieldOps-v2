import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/controllers/auth_controller.dart';
import '../../../core/outbox/outbox_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../attendance/controllers/attendance_controller.dart';
import '../../more/screens/attendance_history_screen.dart';
import '../../more/screens/leave_screen.dart';
import '../widgets/punch_hero.dart';
import 'report_issue_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final att = Get.find<AttendanceController>();
    final outbox = Get.find<OutboxService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await att.loadToday();
            await outbox.flush();
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Obx(() {
                auth.profile.value;
                auth.homeWard.value;
                return _Header(name: auth.displayName, ward: auth.wardName);
              }),
              const SizedBox(height: 16),
              Obx(() {
                final log = att.todayLog.value;
                final t = DateFormat('HH:mm');
                final inAt = log?.checkin?.at.toLocal();
                final outAt = log?.checkout?.at.toLocal();
                return PunchHero(
                  state: att.isCheckedOut
                      ? DutyState.dayComplete
                      : (att.isCheckedIn ? DutyState.onDuty : DutyState.notCheckedIn),
                  shiftLabel: _shiftLabel(att.shift.value),
                  checkInTime: inAt == null ? null : t.format(inAt),
                  checkOutTime: outAt == null ? null : t.format(outAt),
                  hours: att.hoursWorked,
                  lateMinutes: (log?.isLate ?? false) ? log!.lateMinutes.toInt() : null,
                  failure: att.loadFailure.value?.message(AuthController.lang),
                  waiting: att.isLoading.value && log == null,
                  onPunch: () => Get.toNamed(att.isCheckedIn ? AppRoutes.checkOutFlow : AppRoutes.checkInFlow),
                );
              }),
              Obx(() => outbox.pending.value == 0
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(children: [
                        const Icon(Icons.cloud_upload_outlined, size: 20, color: AppColors.warning),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('pending_upload'.trParams({'n': '${outbox.pending.value}'}),
                              style: const TextStyle(color: AppColors.warning, fontSize: 14)),
                        ),
                      ]),
                    )),
              const SizedBox(height: 16),
              _ActionTile(
                icon: Icons.history,
                label: 'attendance_history'.tr,
                onTap: () => Get.to(() => const AttendanceHistoryScreen()),
              ),
              _ActionTile(
                icon: Icons.event_busy,
                label: 'leave_and_corrections'.tr,
                onTap: () => Get.to(() => const LeaveScreen()),
              ),
              _ActionTile(
                icon: Icons.report_problem_outlined,
                label: 'report_issue'.tr,
                onTap: () => Get.to(() => const ReportIssueScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _shiftLabel(EffectiveShiftDto? s) =>
      s == null ? 'no_shift_today'.tr : '${'shift'.tr}: ${s.startTime} – ${s.endTime}';
}

class _Header extends StatelessWidget {
  final String name;
  final String ward;
  const _Header({required this.name, required this.ward});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${'greeting_prefix'.tr}, $name',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          if (ward.isNotEmpty)
            Text(ward, style: const TextStyle(color: AppColors.subtle, fontSize: 15)),
        ],
      );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Icon(icon, color: AppColors.primary, size: 30),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.subtle),
                ]),
              ),
            ),
          ),
        ),
      );
}
