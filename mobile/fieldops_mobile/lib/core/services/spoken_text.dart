/// Pure helpers that make the phone's text-to-speech sound better: which voice to
/// use, and how to shape the text before it is read. No plugin, clock or network.
library;

/// Android's best speech engine for Indian languages, when the phone has it.
const googleTtsEngine = 'com.google.android.tts';

const _qualityRank = {'very high': 5, 'high': 4, 'normal': 3, 'low': 2, 'very low': 1};
const _latencyRank = {'very low': 1, 'low': 2, 'normal': 3, 'high': 4, 'very high': 5};

/// The best voice for [locale] (such as `mr-IN`) among the engine's [voices], as
/// `{name, locale}` for `setVoice`, or null to keep the engine's default.
///
/// Only voices that work offline count: field staff are often without a network,
/// and an online voice would send the text to the engine's servers. Highest
/// quality first, then lowest latency, then a name ending in `-local`.
Map<String, String>? pickVoice(Iterable<Object?> voices, String locale) {
  final wanted = locale.toLowerCase().replaceAll('_', '-');
  final candidates = <Map<String, String>>[];
  for (final v in voices) {
    if (v is! Map) continue;
    final name = '${v['name'] ?? ''}';
    final voiceLocale = '${v['locale'] ?? ''}'.toLowerCase().replaceAll('_', '-');
    if (name.isEmpty || voiceLocale != wanted) continue;
    if ('${v['network_required']}' == '1' || name.toLowerCase().contains('network')) continue;
    if ('${v['features'] ?? ''}'.contains('notInstalled')) continue;
    candidates.add({
      'name': name,
      'locale': '${v['locale']}',
      'quality': '${v['quality'] ?? ''}',
      'latency': '${v['latency'] ?? ''}',
    });
  }
  if (candidates.isEmpty) return null;
  int score(Map<String, String> v) =>
      (_qualityRank[v['quality']] ?? 0) * 100 -
      (_latencyRank[v['latency']] ?? 3) * 10 +
      (v['name']!.endsWith('-local') ? 1 : 0);
  candidates.sort((a, b) {
    final byScore = score(b).compareTo(score(a));
    return byScore != 0 ? byScore : a['name']!.compareTo(b['name']!);
  });
  final best = candidates.first;
  return {'name': best['name']!, 'locale': best['locale']!};
}

/// Shapes [parts] into one utterance that the voice reads naturally:
/// - every part ends a sentence, so the voice pauses between instructions
///   instead of running "Good" into "Blink your eyes";
/// - a hyphen inside a word (`चेक-इन`, `Check-in`) becomes a space, so it is not
///   read as "dash" or swallowed;
/// - Marathi text read by a Hindi voice (a phone without a Marathi voice) has the
///   letters Hindi voices skip or garble replaced by their nearest sound:
///   ळ → ल and the eyelash ऱ → र.
String speakable(List<String> parts, {required String textLanguage, required String ttsLanguage}) {
  final hindiVoiceForMarathi = textLanguage == 'mr' && !ttsLanguage.toLowerCase().startsWith('mr');
  final sentences = <String>[];
  for (final raw in parts) {
    var s = raw.trim().replaceAllMapped(RegExp(r'(\S)-(\S)'), (m) => '${m[1]} ${m[2]}');
    if (hindiVoiceForMarathi) s = s.replaceAll('ळ', 'ल').replaceAll('ऱ', 'र');
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    if (s.isEmpty) continue;
    if (!RegExp(r'[.!?।]$').hasMatch(s)) s = '$s${_fullStop(textLanguage)}';
    sentences.add(s);
  }
  return sentences.join(' ');
}

String _fullStop(String textLanguage) => textLanguage == 'hi' ? '।' : '.';
