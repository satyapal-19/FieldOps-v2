import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/features/copresence/add_worker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

void main() {
  test('form rules', () {
    for (final ok in ['SMK-W-0042', 'ab', ' w1 ']) {
      expect(WorkerFormRules.code(ok), isNull, reason: ok);
    }
    for (final bad in [null, '', 'a', '-AB', 'A B', 'x' * 21]) {
      expect(WorkerFormRules.code(bad), isNotNull, reason: '$bad');
    }
    for (final ok in ['9812345678', '+91 98123 45678', '09812345678']) {
      expect(WorkerFormRules.phone(ok), isNull, reason: ok);
    }
    for (final bad in [null, '', '12345', '1812345678', '98123456789']) {
      expect(WorkerFormRules.phone(bad), isNotNull, reason: '$bad');
    }
    expect(WorkerFormRules.name(' '), isNotNull);
  });

  group('screen', () {
    late FakeAdapter adapter;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      adapter = FakeAdapter((o) async {
        if (!o.path.endsWith('/staff/workers')) return (503, {'code': 'SERVICE_UNAVAILABLE'});
        return (201, {'staff': profileJson(), 'placedToday': true});
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
      final api =
          Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
      Get.put(AuthController()).profile.value = api.client.serializers
          .deserializeWith(StaffProfileDto.serializer, {...profileJson(), 'shiftStart': '07:00'});
    });
    tearDown(Get.reset);

    Widget app(String lang) => GetMaterialApp(
          translations: AppTranslations(),
          locale: Locale(lang, 'IN'),
          fallbackLocale: const Locale('en', 'IN'),
          home: const AddWorkerScreen(),
        );

    testWidgets('sends only personal details, with the squad shift, after the checks pass', (tester) async {
      await tester.pumpWidget(app('en'));
      final submit = find.widgetWithText(FilledButton, 'Add worker');
      await tester.scrollUntilVisible(submit, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(submit);
      await tester.pump();
      expect(adapter.requests, isEmpty);

      await tester.scrollUntilVisible(find.byType(TextFormField).first, -200,
          scrollable: find.byType(Scrollable).first);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'SMK-W-1');
      await tester.enterText(fields.at(1), 'Sunil Patil');
      await tester.enterText(fields.at(3), '9812345678');
      await tester.scrollUntilVisible(submit, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(submit);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(adapter.requests.single.data, {
        'employeeCode': 'SMK-W-1',
        'fullName': 'Sunil Patil',
        'phone': '9812345678',
        'department': 'SANITATION',
        'shiftStart': '07:00',
        'shiftEnd': '14:00',
      });
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    for (final lang in ['mr', 'hi', 'en', 'kn']) {
      testWidgets('fits a small phone in $lang', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(lang));
        expect(tester.takeException(), isNull);
      });
    }
  });

  test('every new text exists in all four languages', () {
    final tables = AppTranslations().keys;
    final keys = tables['en']!.keys.where((k) =>
        k.startsWith('worker_') || const ['add_worker', 'add_another_worker', 'shift_start', 'shift_end', 'my_team'].contains(k));
    expect(keys, contains('add_worker'));
    for (final lang in ['mr', 'hi', 'kn']) {
      expect(keys.where((k) => !tables[lang]!.containsKey(k)), isEmpty, reason: lang);
    }
  });
}
