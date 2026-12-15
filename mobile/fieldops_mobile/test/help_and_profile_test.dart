import 'dart:io';

import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/features/more/help_desk_contact.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _app(Widget child, String lang) => GetMaterialApp(
      translations: AppTranslations(),
      locale: Locale(lang, 'IN'),
      fallbackLocale: const Locale('en', 'IN'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  const languages = ['mr', 'hi', 'en', 'kn'];
  final texts = AppTranslations().keys;

  test('the help says in every language that check-in needs the internet', () {
    const needsInternet = {'mr': 'इंटरनेट लागते', 'hi': 'इंटरनेट ज़रूरी', 'en': 'needs the internet', 'kn': 'ಇಂಟರ್ನೆಟ್ ಬೇಕು'};
    for (final lang in languages) {
      expect(texts[lang]!['faq_a2'], contains(needsInternet[lang]!), reason: lang);
      expect(texts[lang]!['support_contact_none'], isNotEmpty, reason: lang);
    }
  });

  for (final lang in languages) {
    testWidgets('no help desk number in the build: ask the supervisor ($lang)', (tester) async {
      await tester.pumpWidget(_app(const HelpDeskContact(phone: '', email: ''), lang));
      expect(find.text(texts[lang]!['support_contact_none']!), findsOneWidget);
      expect(find.byIcon(Icons.call), findsNothing);
      expect(find.byIcon(Icons.send), findsNothing);
    });
  }

  testWidgets('a configured help desk offers call and email', (tester) async {
    await tester.pumpWidget(_app(const HelpDeskContact(phone: '0000 000 000', email: 'help@example.test'), 'en'));
    expect(find.text('0000 000 000'), findsOneWidget);
    expect(find.text('help@example.test'), findsOneWidget);
    expect(find.byIcon(Icons.call), findsOneWidget);
    expect(find.byIcon(Icons.send), findsOneWidget);
  });

  test('no phone number or email address is written into the More screen', () {
    final source = File('lib/features/more/screens/more_screen.dart').readAsStringSync();
    expect(RegExp(r'[0-9०-९]{5,}|@smk').allMatches(source.replaceAll(RegExp(r'0x[0-9A-F]+'), '')), isEmpty);
  });
}
