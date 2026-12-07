import 'package:fieldops_mobile/core/services/spoken_text.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> v(String name, String locale,
        {String quality = 'normal', String latency = 'normal', String network = '0', String features = ''}) =>
    {
      'name': name,
      'locale': locale,
      'quality': quality,
      'latency': latency,
      'network_required': network,
      'features': features,
    };

void main() {
  group('pickVoice', () {
    test('picks the highest-quality offline voice for the language', () {
      final voices = [
        v('mr-in-x-mrc-local', 'mr-IN', quality: 'normal'),
        v('mr-in-x-mrf-local', 'mr-IN', quality: 'very high'),
        v('hi-in-x-hia-local', 'hi-IN', quality: 'very high'),
      ];
      expect(pickVoice(voices, 'mr-IN'), {'name': 'mr-in-x-mrf-local', 'locale': 'mr-IN'});
    });

    test('never picks an online voice, even a better one', () {
      final voices = [
        v('mr-in-x-mrf-network', 'mr-IN', quality: 'very high'),
        v('mr-in-x-mrb', 'mr-IN', quality: 'very high', network: '1'),
        v('mr-in-x-mrc-local', 'mr-IN', quality: 'normal'),
      ];
      expect(pickVoice(voices, 'mr-IN')!['name'], 'mr-in-x-mrc-local');
    });

    test('skips voices whose data is not downloaded', () {
      final voices = [
        v('kn-in-x-kna-local', 'kn-IN', quality: 'very high', features: 'networkTimeoutMs\tnotInstalled'),
        v('kn-in-x-knb-local', 'kn-IN', quality: 'high'),
      ];
      expect(pickVoice(voices, 'kn-IN')!['name'], 'kn-in-x-knb-local');
    });

    test('same quality: lower latency, then a -local name', () {
      final voices = [
        v('en-in-x-ena', 'en-IN', quality: 'high', latency: 'normal'),
        v('en-in-x-enb-local', 'en-IN', quality: 'high', latency: 'normal'),
        v('en-in-x-enc', 'en-IN', quality: 'high', latency: 'high'),
      ];
      expect(pickVoice(voices, 'en-IN')!['name'], 'en-in-x-enb-local');
    });

    test('matches the locale whatever its case or separator', () {
      expect(pickVoice([v('x', 'mr_in')], 'mr-IN')!['name'], 'x');
    });

    test('null when the engine lists nothing usable, so the default voice stays', () {
      expect(pickVoice([], 'mr-IN'), isNull);
      expect(pickVoice([v('hi', 'hi-IN'), 'junk', null], 'mr-IN'), isNull);
    });
  });

  group('speakable', () {
    test('every instruction ends a sentence, so the voice pauses between them', () {
      expect(speakable(['Good.', 'Blink your eyes'], textLanguage: 'en', ttsLanguage: 'en-IN'),
          'Good. Blink your eyes.');
      expect(speakable(['छान.', 'हसा'], textLanguage: 'mr', ttsLanguage: 'mr-IN'), 'छान. हसा.');
      expect(speakable(['बहुत अच्छा।', 'मुस्कुराएं'], textLanguage: 'hi', ttsLanguage: 'hi-IN'),
          'बहुत अच्छा। मुस्कुराएं।');
    });

    test('a hyphen inside a word becomes a space', () {
      expect(speakable(['चेक-इन नोंदवले'], textLanguage: 'mr', ttsLanguage: 'mr-IN'), 'चेक इन नोंदवले.');
      expect(speakable(['Check-in recorded'], textLanguage: 'en', ttsLanguage: 'en-IN'), 'Check in recorded.');
    });

    test('Marathi read by a Hindi voice: ळ and ऱ become sounds it can say', () {
      expect(
        speakable(['डोळे मिचकावा', 'सरळ कॅमेऱ्याकडे पाहा'], textLanguage: 'mr', ttsLanguage: 'hi-IN'),
        'डोले मिचकावा. सरल कॅमेर्याकडे पाहा.',
      );
    });

    test('a Marathi voice keeps Marathi letters as written', () {
      expect(speakable(['डोळे मिचकावा'], textLanguage: 'mr', ttsLanguage: 'mr-IN'), 'डोळे मिचकावा.');
    });

    test('skips empty parts and extra spaces', () {
      expect(speakable(['  ', ' Smile  now '], textLanguage: 'en', ttsLanguage: 'en-IN'), 'Smile now.');
    });
  });
}
