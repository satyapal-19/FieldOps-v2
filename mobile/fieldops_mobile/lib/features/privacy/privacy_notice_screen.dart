import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/controllers/auth_controller.dart';
import '../../core/controllers/locale_controller.dart';
import '../../core/services/voice_guide.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';
import 'privacy_controller.dart';

/// The privacy notice with the person's answer. As a [gate] it stands in front
/// of the app until answered; from More it shows the answer and lets them change it.
class PrivacyNoticeScreen extends StatefulWidget {
  final bool gate;
  const PrivacyNoticeScreen({super.key, this.gate = false});

  @override
  State<PrivacyNoticeScreen> createState() => _PrivacyNoticeScreenState();
}

class _PrivacyNoticeScreenState extends State<PrivacyNoticeScreen> {
  final _privacy = Get.find<PrivacyController>();
  final _locale = Get.find<LocaleController>();
  final _voice = Get.find<VoiceGuide>();

  @override
  void initState() {
    super.initState();
    // After the first frame: loading changes state this screen listens to.
    WidgetsBinding.instance.addPostFrameCallback((_) => _privacy.loadNotice());
  }

  @override
  void dispose() {
    _voice.stop();
    super.dispose();
  }

  Future<void> _answer(AnswerPrivacyNoticeDtoDecisionEnum decision) async {
    _voice.stop(); // not awaited: a stuck speech engine must never hold up an answer
    try {
      await _privacy.answer(decision, _locale.currentLocale.value.languageCode);
      Notify.ok((_privacy.mayCheckIn ? 'privacy_saved_yes' : 'privacy_saved_no').tr);
    } catch (e) {
      Notify.failure(e);
    }
  }

  Future<void> _confirmWithdraw() async {
    final sure = await Get.dialog<bool>(AlertDialog(
      title: Text('privacy_withdraw'.tr),
      content: Text('privacy_withdraw_confirm'.tr),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Get.back(result: true),
          child: Text('privacy_withdraw'.tr),
        ),
      ],
    ));
    if (sure == true) await _answer(AnswerPrivacyNoticeDtoDecisionEnum.WITHDRAWN);
  }

  void _readAloud(PrivacyNoticeDto notice) => _voice.read({
        for (final t in notice.texts)
          t.language.name: [
            t.title,
            for (final s in t.sections) ...[s.heading, s.body],
            t.consent,
          ],
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('privacy'.tr),
        automaticallyImplyLeading: !widget.gate,
        actions: [
          if (widget.gate)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'logout'.tr,
              onPressed: Get.find<AuthController>().signOut,
            ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final language = _locale.currentLocale.value.languageCode;
          final notice = _privacy.notice.value;
          if (notice == null) {
            final failure = _privacy.noticeFailure.value;
            return Center(
              child: failure == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(failure.message(AuthController.lang), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: _privacy.loadNotice, child: Text('retry'.tr)),
                      ]),
                    ),
            );
          }
          final text = notice.texts.firstWhere(
            (t) => t.language.name == language,
            orElse: () => notice.texts.first,
          );
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(spacing: 8, children: [
                for (final l in LocaleController.supportedLocales)
                  ChoiceChip(
                    label: Text(l['name'] as String),
                    selected: l['code'] == language,
                    onSelected: (_) {
                      _voice.stop();
                      _locale.changeLocale(l['code'] as String);
                    },
                  ),
              ]),
              const SizedBox(height: 12),
              Text(text.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _readAloud(notice),
                  icon: const Icon(Icons.volume_up),
                  label: Text('privacy_listen'.tr),
                ),
              ),
              for (final s in text.sections) ...[
                const SizedBox(height: 16),
                Text(s.heading, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(s.body, style: const TextStyle(fontSize: 15, height: 1.45)),
              ],
              const SizedBox(height: 16),
              Text('privacy_contact'.tr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                notice.contactName == null
                    ? 'privacy_contact_none'.tr
                    : [notice.contactName, notice.contactPhone, notice.contactEmail].nonNulls.join('\n'),
                style: const TextStyle(fontSize: 15, height: 1.45),
              ),
              const Divider(height: 32),
              ..._answerPart(text),
              const SizedBox(height: 16),
            ],
          );
        }),
      ),
    );
  }

  /// Agreeing and refusing get buttons of the same size: refusing is a real choice.
  List<Widget> _answerPart(PrivacyNoticeTextDto text) {
    final busy = _privacy.isSaving.value;
    final current = _privacy.state.value;
    const size = Size.fromHeight(52);

    if (current != null && current.hasConsent) {
      return [
        Row(children: [
          const Icon(Icons.check_circle, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(child: Text('privacy_you_agreed'.tr, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: size, foregroundColor: AppColors.error),
          onPressed: busy ? null : _confirmWithdraw,
          child: Text('privacy_withdraw'.tr),
        ),
      ];
    }
    final saidNo = current != null && !current.needsAnswer;
    return [
      if (saidNo) ...[
        Text('privacy_you_refused'.tr,
            style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
      ],
      Text(text.consent, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.4)),
      const SizedBox(height: 16),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: size),
        onPressed: busy ? null : () => _answer(AnswerPrivacyNoticeDtoDecisionEnum.ACCEPTED),
        child: Text('privacy_agree'.tr),
      ),
      if (!saidNo) ...[
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: size),
          onPressed: busy ? null : () => _answer(AnswerPrivacyNoticeDtoDecisionEnum.DECLINED),
          child: Text('privacy_refuse'.tr),
        ),
      ],
    ];
  }
}
