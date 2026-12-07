import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/core/theme/app_theme.dart';
import 'package:fieldops_mobile/features/attendance/widgets/face_scan_view.dart';
import 'package:fieldops_mobile/features/home/widgets/punch_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _app(Widget child, {String lang = 'mr'}) => GetMaterialApp(
      translations: AppTranslations(),
      locale: Locale(lang, 'IN'),
      fallbackLocale: const Locale('en', 'IN'),
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    );

/// A small phone at full width: the longest text must still fit.
void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('PunchHero', () {
    testWidgets('not checked in: one easy-to-tap button that starts the punch', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(_app(
        PunchHero(state: DutyState.notCheckedIn, onPunch: () => tapped++),
        lang: 'en',
      ));
      expect(find.text('Not checked in'), findsOneWidget);
      final button = find.byType(ElevatedButton);
      // A comfortable touch target (Material minimum is 48), without a giant card.
      expect(tester.getSize(button).height, inInclusiveRange(48, 64));
      await tester.tap(button);
      expect(tapped, 1);
    });

    testWidgets('on duty offers check-out and shows the times', (tester) async {
      await tester.pumpWidget(_app(
        PunchHero(state: DutyState.onDuty, checkInTime: '08:02', hours: '3h', onPunch: () {}),
        lang: 'en',
      ));
      expect(find.text('You are on duty'), findsOneWidget);
      expect(find.text('Check Out'), findsWidgets);
      expect(find.text('08:02'), findsOneWidget);
    });

    testWidgets('day complete has no button', (tester) async {
      await tester.pumpWidget(_app(
        PunchHero(state: DutyState.dayComplete, checkInTime: '08:02', checkOutTime: '16:00', onPunch: () {}),
        lang: 'en',
      ));
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('the button waits while today is still unknown', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(_app(
        PunchHero(state: DutyState.notCheckedIn, waiting: true, onPunch: () => tapped++),
      ));
      await tester.tap(find.byType(ElevatedButton), warnIfMissed: false);
      expect(tapped, 0);
    });

    for (final lang in ['mr', 'hi', 'en', 'kn']) {
      testWidgets('fits a small phone in $lang', (tester) async {
        _smallPhone(tester);
        await tester.pumpWidget(_app(
          SingleChildScrollView(
            child: PunchHero(
              state: DutyState.onDuty,
              shiftLabel: 'Shift: 08:00 – 16:00',
              checkInTime: '08:02',
              hours: '3h',
              lateMinutes: 12,
              onPunch: () {},
            ),
          ),
          lang: lang,
        ));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('FaceScanView', () {
    Widget scan(String prompt, {bool capturing = false, bool mirrored = true, String lang = 'en'}) => _app(
          FaceScanView(
            camera: null,
            promptKey: prompt,
            completed: 1,
            total: 2,
            capturing: capturing,
            mirrored: mirrored,
          ),
          lang: lang,
        );

    testWidgets('shows the instruction, why, and progress', (tester) async {
      await tester.pumpWidget(scan('liveness_blink'));
      expect(find.text('Blink your eyes'), findsOneWidget);
      expect(find.text('Making sure it is really you'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.circle_outlined), findsOneWidget);
    });

    testWidgets('the arrow follows the head on the screen', (tester) async {
      await tester.pumpWidget(scan('liveness_turn_left'));
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await tester.pumpWidget(scan('liveness_turn_left', mirrored: false));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('capturing replaces the instruction', (tester) async {
      await tester.pumpWidget(scan('liveness_blink', capturing: true));
      expect(find.text('Hold still. Taking the photo.'), findsOneWidget);
    });

    for (final lang in ['mr', 'hi', 'en', 'kn']) {
      for (final prompt in ['voice_no_face', 'liveness_turn_right']) {
        testWidgets('$prompt fits a small phone in $lang', (tester) async {
          _smallPhone(tester);
          await tester.pumpWidget(scan(prompt, lang: lang));
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
