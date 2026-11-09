import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';

enum DutyState { notCheckedIn, onDuty, dayComplete }

/// The one thing a worker opens the app for: where they stand today, in a plain
/// sentence, and one very large button for what to do next.
class PunchHero extends StatelessWidget {
  final DutyState state;
  final String? shiftLabel;
  final String? checkInTime;
  final String? checkOutTime;
  final String? hours;
  final int? lateMinutes;
  final String? failure;

  /// Today's record is still loading and none is known yet; the button waits, so
  /// nobody who has already checked in is offered "Check in".
  final bool waiting;
  final VoidCallback onPunch;

  const PunchHero({
    super.key,
    required this.state,
    required this.onPunch,
    this.shiftLabel,
    this.checkInTime,
    this.checkOutTime,
    this.hours,
    this.lateMinutes,
    this.failure,
    this.waiting = false,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, title, tint) = switch (state) {
      DutyState.notCheckedIn => (Icons.schedule, 'not_checked_in'.tr, AppColors.subtle),
      DutyState.onDuty => (Icons.check_circle, 'home_on_duty'.tr, AppColors.success),
      DutyState.dayComplete => (Icons.task_alt, 'day_complete'.tr, AppColors.success),
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: state == DutyState.notCheckedIn ? AppColors.surface : AppColors.primarySurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shiftLabel != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(shiftLabel!, style: const TextStyle(color: AppColors.subtle, fontSize: 15)),
            ),
          Row(children: [
            Icon(icon, size: 36, color: tint),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            ),
          ]),
          if (checkInTime != null) ...[
            const SizedBox(height: 16),
            Row(children: [
              _Stat(label: 'home_time_in'.tr, value: checkInTime!),
              _Stat(label: 'home_time_out'.tr, value: checkOutTime ?? '—'),
              _Stat(label: 'hours'.tr, value: hours ?? '—'),
            ]),
          ],
          if (lateMinutes != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('${'late_by'.tr} $lateMinutes ${'minutes'.tr}',
                  style: const TextStyle(color: AppColors.late, fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          if (failure != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(failure!, style: const TextStyle(color: AppColors.error, fontSize: 14)),
            ),
          if (state != DutyState.dayComplete) ...[
            const SizedBox(height: 20),
            _PunchButton(checkOut: state == DutyState.onDuty, waiting: waiting, onPressed: onPunch),
            const SizedBox(height: 10),
            Text(
              state == DutyState.onDuty ? 'home_checkout_hint'.tr : 'home_checkin_hint'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.subtle, fontSize: 15),
            ),
          ],
        ],
      ),
    );
  }
}

class _PunchButton extends StatelessWidget {
  final bool checkOut;
  final bool waiting;
  final VoidCallback onPressed;
  const _PunchButton({required this.checkOut, required this.waiting, required this.onPressed});

  @override
  Widget build(BuildContext context) => ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(96),
          backgroundColor: checkOut ? AppColors.error : AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: waiting ? null : onPressed,
        child: waiting
            ? const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(checkOut ? Icons.logout : Icons.fingerprint, size: 38),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(checkOut ? 'check_out'.tr : 'check_in'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                ),
              ]),
      );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.subtle, fontSize: 13)),
        ]),
      );
}
