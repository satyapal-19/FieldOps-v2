import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';

enum DutyState { notCheckedIn, onDuty, dayComplete }

/// Today's attendance card: status, check-in / check-out / hours, and the punch
/// button. Compact, in the same style as the rest of the app.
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
    final (status, tint) = switch (state) {
      DutyState.notCheckedIn => ('not_checked_in'.tr, AppColors.subtle),
      DutyState.onDuty => ('home_on_duty'.tr, AppColors.success),
      DutyState.dayComplete => ('day_complete'.tr, AppColors.success),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('today'.tr, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: waiting
                ? const Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : Text(status,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontWeight: FontWeight.w700, color: tint)),
          ),
        ]),
        if (shiftLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(shiftLabel!, style: const TextStyle(color: AppColors.subtle, fontSize: 12)),
          ),
        if (failure != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(failure!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
          ),
        const SizedBox(height: 12),
        Row(children: [
          _Stat(label: 'home_time_in'.tr, value: checkInTime ?? '—'),
          _Stat(label: 'home_time_out'.tr, value: checkOutTime ?? '—'),
          _Stat(label: 'hours'.tr, value: hours ?? '—'),
        ]),
        if (lateMinutes != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('${'late_by'.tr} $lateMinutes ${'minutes'.tr}',
                style: const TextStyle(color: AppColors.late)),
          ),
        if (state != DutyState.dayComplete) ...[
          const SizedBox(height: 16),
          _PunchButton(checkOut: state == DutyState.onDuty, waiting: waiting, onPressed: onPunch),
        ],
      ]),
    );
  }
}

class _PunchButton extends StatelessWidget {
  final bool checkOut;
  final bool waiting;
  final VoidCallback onPressed;
  const _PunchButton({required this.checkOut, required this.waiting, required this.onPressed});

  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: checkOut ? AppColors.error : AppColors.primary,
          foregroundColor: Colors.white,
        ),
        onPressed: waiting ? null : onPressed,
        icon: waiting
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(checkOut ? Icons.logout : Icons.login),
        label: Text(checkOut ? 'check_out'.tr : 'check_in'.tr,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.subtle, fontSize: 12)),
        ]),
      );
}
