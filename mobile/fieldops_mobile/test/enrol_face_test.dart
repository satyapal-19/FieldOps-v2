import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/features/copresence/enrol_face_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

void main() {
  const workerId = '00000000-0000-0000-0000-000000000001';
  late FakeAdapter adapter;
  late StaffProfileDto worker;
  late int stored;
  late bool consent;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    stored = 0;
    consent = true;
    Map<String, Object?> row(int i) => {
          'id': '00000000-0000-0000-0000-00000000010$i',
          'staffId': workerId,
          'createdAt': '2026-12-15T00:00:00.000Z',
        };
    adapter = FakeAdapter((o) async {
      if (o.method == 'POST') {
        if (!consent) return (422, {'code': 'PRIVACY_CONSENT_MISSING'});
        return (201, row(stored++));
      }
      return (200, {'items': [for (var i = 0; i < stored; i++) row(i)], 'remaining': 5 - stored});
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
    final api = Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
    Get.put(AuthController());
    worker = api.client.serializers.deserializeWith(StaffProfileDto.serializer, profileJson(id: workerId))!;
  });
  tearDown(Get.reset);

  final face = Uint8List.fromList(List.filled(120, 7));
  Widget app(String lang, {bool cancel = false}) => GetMaterialApp(
        translations: AppTranslations(),
        locale: Locale(lang, 'IN'),
        fallbackLocale: const Locale('en', 'IN'),
        home: EnrolFaceScreen(worker: worker, takePhoto: () async => cancel ? null : face),
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Iterable<RequestOptions> posts() => adapter.requests.where((r) => r.method == 'POST');

  testWidgets('sends the cropped face for this worker and shows the new count', (tester) async {
    await tester.pumpWidget(app('en'));
    await settle(tester);
    await tester.tap(find.text('Take photo'));
    await settle(tester);
    expect(posts().single.data, {'staffId': workerId, 'imageBase64': base64Encode(face)});
    expect(find.text('Photos added: 1'), findsOneWidget);
  });

  testWidgets('a cancelled photo sends nothing', (tester) async {
    await tester.pumpWidget(app('en', cancel: true));
    await settle(tester);
    await tester.tap(find.text('Take photo'));
    await settle(tester);
    expect(posts(), isEmpty);
  });

  testWidgets('without consent nothing is added and it can be tried again', (tester) async {
    consent = false;
    await tester.pumpWidget(app('en'));
    await settle(tester);
    await tester.tap(find.text('Take photo'));
    await settle(tester);
    expect(find.text('No face photo yet'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.bySubtype<FilledButton>()).onPressed, isNotNull);
  });

  testWidgets('stops at five photos', (tester) async {
    stored = 5;
    await tester.pumpWidget(app('en'));
    await settle(tester);
    expect(tester.widget<FilledButton>(find.bySubtype<FilledButton>()).onPressed, isNull);
  });

  for (final lang in ['mr', 'hi', 'en', 'kn']) {
    testWidgets('fits a small phone in $lang', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(lang));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
