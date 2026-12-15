import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/controllers/auth_controller.dart';
import '../../../core/outbox/outbox_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../attendance/controllers/attendance_controller.dart';
import '../../inbox/inbox_screen.dart';
import '../../more/screens/attendance_history_screen.dart';
import '../../more/screens/leave_screen.dart';
import '../../privacy/privacy_controller.dart';
import '../../privacy/privacy_notice_screen.dart';
import '../../appeals/appeals_controller.dart';
import '../../appeals/review_appeals_screen.dart';
import '../../setup/phone_setup.dart';
import '../../setup/phone_setup_screen.dart';
import '../widgets/punch_hero.dart';
import 'report_issue_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final att = Get.find<AttendanceController>();
    final outbox = Get.find<OutboxService>();
    final privacy = Get.find<PrivacyController>();
    final setup = Get.find<PhoneSetupController>();
    final appeals = Get.find<AppealsController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await att.loadToday();
            await privacy.load();
            await appeals.load();
            await outbox.flush();
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Obx(() {
                auth.profile.value;
                auth.homeWard.value;
                return _Header(
                  name: auth.displayName,
                  subtitle: [auth.wardName, auth.department].where((s) => s.isNotEmpty).join(' · '),
                  role: 'role_${auth.staffRole}'.tr,
                );
              }),
              Obx(() => outbox.pending.value == 0
                  ? const SizedBox(height: 12)
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(children: [
                        const Icon(Icons.cloud_upload_outlined, size: 18, color: AppColors.warning),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('pending_upload'.trParams({'n': '${outbox.pending.value}'}),
                              style: const TextStyle(color: AppColors.warning, fontSize: 13)),
                        ),
                      ]),
                    )),
              Obx(() => privacy.mayCheckIn
                  ? const SizedBox.shrink()
                  : _Notice(
                      icon: Icons.privacy_tip_outlined,
                      text: 'privacy_you_refused'.tr,
                      onTap: () => Get.to(() => const PrivacyNoticeScreen()),
                    )),
              Obx(() {
                auth.profile.value;
                return setup.incomplete && setup.applies
                    ? _Notice(
                        icon: Icons.battery_alert,
                        text: 'setup_card'.tr,
                        onTap: () => Get.to(() => const PhoneSetupScreen()),
                      )
                    : const SizedBox.shrink();
              }),
              Obx(() => appeals.total.value == 0
                  ? const SizedBox.shrink()
                  : _Notice(
                      icon: Icons.rule,
                      text: 'appeals_card'.trParams({
                        'n': '${appeals.total.value}',
                        'late': '${appeals.overdue}',
                      }),
                      onTap: () => Get.to(() => const ReviewAppealsScreen()),
                    )),
              Obx(() => _ShiftStrip(shift: att.shift.value)),
              const SizedBox(height: 12),
              Obx(() {
                final log = att.todayLog.value;
                final t = DateFormat('HH:mm');
                final inAt = log?.checkin?.at.toLocal();
                final outAt = log?.checkout?.at.toLocal();
                return PunchHero(
                  state: att.isCheckedOut
                      ? DutyState.dayComplete
                      : (att.isCheckedIn ? DutyState.onDuty : DutyState.notCheckedIn),
                  checkInTime: inAt == null ? null : t.format(inAt),
                  checkOutTime: outAt == null ? null : t.format(outAt),
                  hours: inAt == null ? null : att.hoursWorked,
                  lateMinutes: (log?.isLate ?? false) ? log!.lateMinutes.toInt() : null,
                  failure: att.loadFailure.value?.message(AuthController.lang),
                  waiting: att.isLoading.value && log == null,
                  onPunch: () {
                    // Without consent there is no face data to match: offer the notice again.
                    if (!privacy.mayCheckIn) {
                      Get.to(() => const PrivacyNoticeScreen());
                      return;
                    }
                    Get.toNamed(att.isCheckedIn ? AppRoutes.checkOutFlow : AppRoutes.checkInFlow);
                  },
                );
              }),
              const SizedBox(height: 16),
              Text('quick_actions'.tr, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  _Action(
                    icon: Icons.history,
                    label: 'attendance_history'.tr,
                    onTap: () => Get.to(() => const AttendanceHistoryScreen()),
                  ),
                  _Action(
                    icon: Icons.event_busy,
                    label: 'leave_and_corrections'.tr,
                    onTap: () => Get.to(() => const LeaveScreen()),
                  ),
                  _Action(
                    icon: Icons.report_problem_outlined,
                    label: 'report_issue'.tr,
                    onTap: () => Get.to(() => const ReportIssueScreen()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final String subtitle;
  final String role;
  const _Header({required this.name, required this.subtitle, required this.role});

  @override
  Widget build(BuildContext context) => Row(children: [
        const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.primarySurface,
          child: Icon(Icons.person, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text(role, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            if (subtitle.isNotEmpty)
              Text(subtitle, style: const TextStyle(color: AppColors.subtle, fontSize: 12)),
          ]),
        ),
        const InboxBell(),
      ]);
}

/// Something to act on, above the day's card.
class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  const _Notice({required this.icon, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.warningSurface,
        child: ListTile(
          leading: Icon(icon, color: AppColors.warning),
          title: Text(text, style: const TextStyle(fontSize: 14)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

class _ShiftStrip extends StatelessWidget {
  final EffectiveShiftDto? shift;
  const _ShiftStrip({required this.shift});

  @override
  Widget build(BuildContext context) {
    final s = shift;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        const Icon(Icons.schedule, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(s == null ? 'no_shift_today'.tr : '${'shift'.tr}: ${s.startTime} – ${s.endTime}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Action({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 11)),
          ]),
        ),
      );
}
