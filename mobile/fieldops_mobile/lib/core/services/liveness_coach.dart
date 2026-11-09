import 'face_liveness.dart';

/// Decides what the worker should be told at each camera frame during the face
/// scan. The screen shows [promptKey] and the voice speaks what [next] returns,
/// so both always say the same thing. Pure: no clock, plugin or network.
class LivenessCoach {
  /// Repeat an instruction the worker has not done yet.
  static const repeatAfter = Duration(seconds: 7);

  /// Face detection drops single frames; only speak up about a real problem.
  static const problemAfter = Duration(seconds: 2);

  static const intro = 'voice_intro';
  static const good = 'voice_good';
  static const noFace = 'voice_no_face';
  static const manyFaces = 'voice_many_faces';

  bool _started = false;
  int _completed = 0;
  String? _spoken;
  DateTime? _spokenAt;
  DateTime? _problemSince;

  /// What the screen shows right now (a translation key).
  String promptKey = promptFor(null);

  /// Instruction for one action; null means all done, look straight ahead.
  static String promptFor(LivenessAction? action) => switch (action) {
        LivenessAction.blink => 'liveness_blink',
        LivenessAction.smile => 'liveness_smile',
        LivenessAction.turnLeft => 'liveness_turn_left',
        LivenessAction.turnRight => 'liveness_turn_right',
        null => 'liveness_look',
      };

  /// Call once per frame, after `tracker.add(sample)`. Returns the translation
  /// keys to speak now, in order; empty means stay quiet.
  List<String> next(LivenessTracker tracker, FaceSample sample, DateTime now) {
    final prompt = promptFor(tracker.current);

    if (!_started) {
      _started = true;
      _completed = tracker.completed;
      promptKey = prompt;
      return _say([intro, prompt], prompt, now);
    }

    if (sample.faceCount != 1) {
      _problemSince ??= now;
      if (now.difference(_problemSince!) < problemAfter) return const [];
      final problem = sample.faceCount == 0 ? noFace : manyFaces;
      promptKey = problem;
      _completed = tracker.completed;
      return _dueOrChanged(problem, now) ? _say([problem], problem, now) : const [];
    }

    _problemSince = null;
    promptKey = prompt;
    final didAction = tracker.completed > _completed;
    _completed = tracker.completed;
    if (didAction) return _say([good, prompt], prompt, now);
    return _dueOrChanged(prompt, now) ? _say([prompt], prompt, now) : const [];
  }

  bool _dueOrChanged(String key, DateTime now) =>
      key != _spoken || now.difference(_spokenAt!) >= repeatAfter;

  List<String> _say(List<String> keys, String last, DateTime now) {
    _spoken = last;
    _spokenAt = now;
    return keys;
  }
}

/// A voice the phone can use, and which translation table to read aloud with it.
class VoiceChoice {
  final String ttsLanguage;
  final String textLanguage;
  const VoiceChoice(this.ttsLanguage, this.textLanguage);
}

/// Best voice for the app language. A phone without a Marathi voice reads the
/// same Devanagari text with its Hindi voice, and any language can fall back to
/// English. A voice already on the phone beats one it would have to download
/// (field staff are often offline). Null means no voice: the screen still works.
VoiceChoice? chooseVoice(
  String appLanguage, {
  required bool Function(String) installed,
  required bool Function(String) available,
}) {
  const hindi = VoiceChoice('hi-IN', 'hi');
  const english = VoiceChoice('en-IN', 'en');
  final candidates = switch (appLanguage) {
    'mr' => const [VoiceChoice('mr-IN', 'mr'), VoiceChoice('hi-IN', 'mr'), english],
    'hi' => const [hindi, english],
    'kn' => const [VoiceChoice('kn-IN', 'kn'), english],
    _ => const [english, VoiceChoice('en-US', 'en')],
  };
  for (final c in candidates) {
    if (installed(c.ttsLanguage)) return c;
  }
  for (final c in candidates) {
    if (available(c.ttsLanguage)) return c;
  }
  return null;
}
