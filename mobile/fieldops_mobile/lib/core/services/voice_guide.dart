import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_failure.dart';
import '../localization/app_translations.dart';
import 'liveness_coach.dart';

/// Speaks instructions aloud with the phone's own text-to-speech engine. Only
/// fixed instruction text is spoken; nothing personal is passed to the engine.
///
/// Voice is a help, never a requirement: every failure here is swallowed and the
/// same instruction is on the screen. A new instruction replaces the one playing.
class VoiceGuide extends GetxService {
  static const _prefKey = 'voice_guide_on';

  final FlutterTts _tts = FlutterTts();
  final enabled = true.obs;

  Future<VoiceChoice?>? _voice;
  String? _voiceFor;

  @override
  void onInit() {
    super.onInit();
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled.value = prefs.getBool(_prefKey) ?? true;
    } catch (e) {
      debugPrint('Voice preference: $e');
    }
  }

  Future<void> toggle() async {
    enabled.value = !enabled.value;
    if (!enabled.value) await stop();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, enabled.value);
    } catch (e) {
      debugPrint('Voice preference: $e');
    }
  }

  /// Speaks translation keys as one sentence, in the app's language when the
  /// phone has a voice for it.
  Future<void> say(List<String> keys) async {
    if (!enabled.value || keys.isEmpty) return;
    try {
      final voice = await _prepare();
      if (voice == null) return;
      final table = AppTranslations().keys[voice.textLanguage]!;
      await _tts.speak(keys.map((k) => table[k] ?? k.tr).join(' '));
    } catch (e) {
      debugPrint('Voice: $e');
    }
  }

  /// Speaks why a punch failed. The server's messages exist in Marathi and
  /// English only (and carry a request ID that is not read out); other languages,
  /// and failures with no [code], get a pointer to the reason on the screen.
  Future<void> sayFailure(String? code) async {
    if (!enabled.value) return;
    try {
      final voice = await _prepare();
      if (voice == null) return;
      final hasText = code != null && (voice.textLanguage == 'mr' || voice.textLanguage == 'en');
      if (hasText) {
        await _tts.speak(ErrorMessages.text(code, voice.textLanguage));
      } else {
        await say(const ['voice_failed']);
      }
    } catch (e) {
      debugPrint('Voice: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('Voice: $e');
    }
  }

  /// A small buzz with each instruction, for streets too loud to hear the phone.
  void buzz() => HapticFeedback.mediumImpact();

  /// One lookup per app language, shared by calls that arrive while it runs.
  Future<VoiceChoice?> _prepare() {
    final appLanguage = Get.locale?.languageCode ?? 'mr';
    if (_voiceFor != appLanguage || _voice == null) {
      _voiceFor = appLanguage;
      _voice = _load(appLanguage);
    }
    return _voice!;
  }

  Future<VoiceChoice?> _load(String appLanguage) async {
    const codes = ['mr-IN', 'hi-IN', 'kn-IN', 'en-IN', 'en-US'];
    final installed = <String>{}, available = <String>{};
    for (final code in codes) {
      if (await _tts.isLanguageAvailable(code) != true) continue;
      available.add(code);
      if (await _isInstalled(code)) installed.add(code);
    }
    final voice = chooseVoice(
      appLanguage,
      installed: installed.contains,
      available: available.contains,
    );
    if (voice != null) {
      await _tts.setLanguage(voice.ttsLanguage);
      // Slower than normal speech: noisy street, and not everyone reads the screen.
      await _tts.setSpeechRate(0.42);
      await _tts.setVolume(1.0);
    }
    return voice;
  }

  /// `isLanguageInstalled` exists on Android only.
  Future<bool> _isInstalled(String code) async {
    try {
      return await _tts.isLanguageInstalled(code) == true;
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
