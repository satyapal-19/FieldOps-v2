import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_failure.dart';
import '../localization/app_translations.dart';
import 'liveness_coach.dart';
import 'spoken_text.dart';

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
      await _tts.speak(_shape(voice, [for (final k in keys) table[k] ?? k.tr]));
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
        await _tts.speak(_shape(voice, [ErrorMessages.text(code, voice.textLanguage)]));
      } else {
        await say(const ['voice_failed']);
      }
    } catch (e) {
      debugPrint('Voice: $e');
    }
  }

  /// Reads a longer text aloud on request (the privacy notice), given per language.
  /// The listener asked for it, so it works with spoken guidance switched off too.
  Future<void> read(Map<String, List<String>> textByLanguage) async {
    try {
      final voice = await _prepare();
      final parts = voice == null ? null : textByLanguage[voice.textLanguage];
      if (voice == null || parts == null) return;
      await _tts.speak(_shape(voice, parts));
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

  static String _shape(VoiceChoice voice, List<String> parts) =>
      speakable(parts, textLanguage: voice.textLanguage, ttsLanguage: voice.ttsLanguage);

  bool _engineChecked = false;

  /// Phones from some makers default to their own speech engine, whose Marathi and
  /// Hindi voices sound robotic or skip letters. Google's engine, when installed,
  /// has clear offline voices for all four app languages, so use it.
  Future<void> _preferGoogleEngine() async {
    if (_engineChecked || defaultTargetPlatform != TargetPlatform.android) return;
    _engineChecked = true;
    try {
      final engines = await _tts.getEngines;
      final current = await _tts.getDefaultEngine;
      if (engines is List && engines.contains(googleTtsEngine) && current != googleTtsEngine) {
        await _tts.setEngine(googleTtsEngine);
      }
    } catch (e) {
      debugPrint('Voice engine: $e');
    }
  }

  /// The clearest offline voice the engine has for [locale]; the engine's own
  /// default for that language when it lists none.
  Future<void> _useBestVoice(String locale) async {
    try {
      final voices = await _tts.getVoices;
      final best = voices is List ? pickVoice(voices, locale) : null;
      if (best != null) await _tts.setVoice(best);
    } catch (e) {
      debugPrint('Voice choice: $e');
    }
  }

  Future<VoiceChoice?> _load(String appLanguage) async {
    await _preferGoogleEngine();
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
      await _useBestVoice(voice.ttsLanguage);
      // 0.5 is normal speed. A little slower for a noisy street, but not so slow
      // that the voice drags its vowels and sounds robotic.
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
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
