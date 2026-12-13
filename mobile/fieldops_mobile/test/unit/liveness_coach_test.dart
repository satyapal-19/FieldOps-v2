import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/core/services/face_liveness.dart';
import 'package:fieldops_mobile/core/services/liveness_coach.dart';
import 'package:flutter_test/flutter_test.dart';

const noOne = FaceSample(faceCount: 0);
const two = FaceSample(faceCount: 2);
FaceSample face({double smile = 0.1}) =>
    FaceSample(faceCount: 1, leftEyeOpen: 0.9, rightEyeOpen: 0.9, smiling: smile, yaw: 0);

void main() {
  final t0 = DateTime.utc(2026, 11, 9, 8);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  group('LivenessCoach', () {
    late LivenessTracker tracker;
    late LivenessCoach coach;

    List<String> frame(FaceSample s, int ms) {
      tracker.add(s);
      return coach.next(tracker, s, at(ms));
    }

    setUp(() {
      tracker = LivenessTracker([LivenessAction.smile, LivenessAction.turnLeft]);
      coach = LivenessCoach();
    });

    test('the first frame explains the scan and gives the first instruction', () {
      expect(frame(face(), 0), ['voice_intro', 'liveness_smile']);
      expect(coach.promptKey, 'liveness_smile');
    });

    test('stays quiet between repeats, then repeats the same instruction', () {
      frame(face(), 0);
      expect(frame(face(), 1000), isEmpty);
      expect(frame(face(), 6999), isEmpty);
      expect(frame(face(), 7000), ['liveness_smile']);
      expect(frame(face(), 7100), isEmpty);
    });

    test('a finished action is praised and the next one follows at once', () {
      frame(face(), 0);
      expect(frame(face(smile: 0.95), 500), ['voice_good', 'liveness_turn_left']);
      expect(coach.promptKey, 'liveness_turn_left');
    });

    test('a dropped frame says nothing; a lost face speaks up after 2 seconds', () {
      frame(face(), 0);
      expect(frame(noOne, 100), isEmpty);
      expect(coach.promptKey, 'liveness_smile');
      expect(frame(noOne, 2099), isEmpty);
      expect(frame(noOne, 2100), ['voice_no_face']);
      expect(coach.promptKey, 'voice_no_face');
      expect(frame(noOne, 2200), isEmpty);
      expect(frame(noOne, 9100), ['voice_no_face']);
    });

    test('a second person gets its own message', () {
      frame(face(), 0);
      frame(two, 100);
      expect(frame(two, 2100), ['voice_many_faces']);
    });

    test('the instruction comes back as soon as the face does', () {
      frame(face(), 0);
      frame(noOne, 100);
      frame(noOne, 2100);
      expect(frame(face(), 2200), ['liveness_smile']);
      expect(coach.promptKey, 'liveness_smile');
    });

    test('progress lost to a missing face restarts the instructions without praise', () {
      frame(face(), 0);
      frame(face(smile: 0.95), 500);
      frame(noOne, 600);
      expect(frame(face(), 700), ['liveness_smile']);
    });

    test('with all actions done it asks for a straight look', () {
      frame(face(), 0);
      frame(face(smile: 0.95), 500);
      const turned = FaceSample(faceCount: 1, yaw: 30);
      expect(frame(turned, 1000), ['voice_good', 'liveness_look']);
    });
  });

  group('chooseVoice', () {
    // (app language, installed, available) → (engine language, text language)
    final cases = <(String, List<String>, List<String>, (String, String)?)>[
      ('mr', ['mr-IN', 'hi-IN'], ['mr-IN', 'hi-IN'], ('mr-IN', 'mr')),
      ('mr', ['hi-IN'], ['mr-IN', 'hi-IN'], ('hi-IN', 'mr')),
      ('mr', ['en-IN'], ['mr-IN', 'en-IN'], ('en-IN', 'en')),
      ('mr', [], ['mr-IN'], ('mr-IN', 'mr')),
      ('hi', ['en-IN'], ['hi-IN', 'en-IN'], ('en-IN', 'en')),
      ('kn', ['kn-IN'], ['kn-IN'], ('kn-IN', 'kn')),
      ('kn', ['hi-IN'], ['hi-IN'], null),
      ('en', ['en-US'], ['en-US'], ('en-US', 'en')),
      ('mr', [], [], null),
    ];
    for (final (lang, installed, available, want) in cases) {
      test('$lang, installed $installed, available $available → $want', () {
        final got = chooseVoice(lang, installed: installed.contains, available: available.contains);
        expect(got == null ? null : (got.ttsLanguage, got.textLanguage), want);
      });
    }
  });

  test('every instruction spoken during the scan exists in all four languages', () {
    const spoken = [
      LivenessCoach.intro,
      LivenessCoach.good,
      LivenessCoach.noFace,
      LivenessCoach.manyFaces,
      'liveness_blink',
      'liveness_smile',
      'liveness_turn_left',
      'liveness_turn_right',
      'liveness_look',
      'liveness_capturing',
      'liveness_why',
      'voice_gps',
      'voice_sending',
      'voice_failed',
      'checkin_done',
      'checkout_done',
      'spot_check_done',
    ];
    final keys = AppTranslations().keys;
    for (final lang in ['mr', 'hi', 'en', 'kn']) {
      for (final key in spoken) {
        expect(keys[lang]![key], isNotNull, reason: '$key missing in $lang');
      }
    }
  });
}
