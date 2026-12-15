import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/env.dart';
import '../../core/theme/app_theme.dart';

/// The IT help desk's phone and email, set when the app is built (`SUPPORT_PHONE`,
/// `SUPPORT_EMAIL`). Without them it sends people to their supervisor or ward office:
/// the app must never show a number nobody answers.
class HelpDeskContact extends StatelessWidget {
  final String phone;
  final String email;

  const HelpDeskContact({super.key, this.phone = Env.supportPhone, this.email = Env.supportEmail});

  @override
  Widget build(BuildContext context) {
    if (phone.isEmpty && email.isEmpty) {
      return _card(
        icon: Icons.info_outline,
        title: 'privacy_contact'.tr,
        text: 'support_contact_none'.tr,
      );
    }
    return Column(children: [
      if (phone.isNotEmpty)
        _card(
          icon: Icons.phone,
          title: 'helpline_phone'.tr,
          text: phone,
          actionIcon: Icons.call,
          action: 'call_now'.tr,
          uri: Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), '')),
        ),
      if (phone.isNotEmpty && email.isNotEmpty) const SizedBox(height: 12),
      if (email.isNotEmpty)
        _card(
          icon: Icons.email_outlined,
          title: 'support_email'.tr,
          text: email,
          actionIcon: Icons.send,
          action: 'email_now'.tr,
          uri: Uri.parse('mailto:$email?subject=FieldOps%20mobile%20support'),
        ),
    ]);
  }

  Widget _card({
    required IconData icon,
    required String title,
    required String text,
    IconData? actionIcon,
    String? action,
    Uri? uri,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          if (uri != null) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () async {
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              },
              icon: Icon(actionIcon, size: 16),
              label: Text(action!),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
