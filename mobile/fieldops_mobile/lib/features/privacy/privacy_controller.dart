import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/api_failure.dart';
import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/services/location_ping_service.dart';

/// The privacy notice and this person's answer to it. The server keeps the
/// answer and refuses face enrolment without a yes; the phone asks, remembers
/// the last known answer for offline use, and stops tracking after a no.
class PrivacyController extends GetxController {
  static const _stateKey = 'privacy_consent_state';
  static const _uuid = Uuid();

  ApiService get _api => Get.find<ApiService>();
  AuthController get _auth => Get.find<AuthController>();

  final Rx<ConsentStateDto?> state = Rx(null);
  final Rx<PrivacyNoticeDto?> notice = Rx(null);
  final Rx<ApiFailure?> noticeFailure = Rx(null);
  final isSaving = false.obs;

  /// The answer being sent: the same retry ID until the server has it.
  ({AnswerPrivacyNoticeDtoDecisionEnum decision, num version, String uuid})? _pending;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.isAuthenticated, (bool signedIn) => signedIn ? load() : _forget());
    if (_auth.isAuthenticated.value) load();
  }

  /// The notice stands in front of the app until it is answered. An unknown
  /// answer (first start without network) does not lock anyone out.
  bool get mustAnswer => state.value?.needsAnswer ?? false;

  /// False only after a known "no": the server has no face data to match then.
  bool get mayCheckIn => state.value?.hasConsent ?? true;

  /// Notice version 1 promised that office staff are not tracked. Their location is recorded
  /// only once the server shows a later version and they have accepted it.
  static const officeTrackingVersion = 2;

  Future<bool> mayTrack() async {
    if (!_auth.isOfficeStaff) return true;
    if (state.value == null) await load();
    final s = state.value;
    return s != null && s.hasConsent && s.currentVersion >= officeTrackingVersion;
  }

  Future<void> load() async {
    try {
      final fresh = (await _api.privacy.privacyControllerMine()).data!;
      await _keep(fresh);
    } catch (e) {
      debugPrint('Privacy consent: $e');
      if (state.value == null) await _loadSaved();
    }
  }

  Future<void> loadNotice() async {
    noticeFailure.value = null;
    try {
      notice.value = (await _api.public.publicPrivacyControllerNotice()).data;
    } catch (e) {
      noticeFailure.value = ApiFailure.from(e);
    }
  }

  /// Sends the answer to the notice on the screen. Throws what the server said.
  Future<void> answer(AnswerPrivacyNoticeDtoDecisionEnum decision, String language) async {
    final shown = notice.value;
    if (shown == null || isSaving.value) return;
    final previous = _pending;
    final pending = previous != null && previous.decision == decision && previous.version == shown.version
        ? previous
        : (decision: decision, version: shown.version, uuid: _uuid.v4());
    _pending = pending;
    isSaving.value = true;
    try {
      final res = await _api.privacy.privacyControllerAnswer(
        answerPrivacyNoticeDto: AnswerPrivacyNoticeDto((b) => b
          ..clientUuid = pending.uuid
          ..noticeVersion = pending.version
          ..decision = decision
          ..language = AnswerPrivacyNoticeDtoLanguageEnum.valueOf(language)),
      );
      _pending = null;
      await _keep(res.data!);
      if (!mayCheckIn) await LocationPingService().stopLiveTracking();
    } catch (e) {
      final failure = ApiFailure.from(e);
      // Nobody may agree to a text that is no longer the notice: show the new one.
      if (failure.code == 'PRIVACY_NOTICE_CHANGED') await loadNotice();
      throw failure;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _keep(ConsentStateDto fresh) async {
    // An answer that arrives after sign-out, or for someone else, is dropped.
    if (fresh.staffId != _auth.staffId) return;
    state.value = fresh;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_stateKey, _api.encode(ConsentStateDto.serializer, fresh));
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = _api.decode(ConsentStateDto.serializer, prefs.getString(_stateKey));
    if (saved != null && saved.staffId == _auth.staffId) state.value = saved;
  }

  Future<void> _forget() async {
    state.value = null;
    _pending = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_stateKey);
  }
}
