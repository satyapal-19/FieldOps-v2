import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/core/services/voice_guide.dart';
import 'package:fieldops_mobile/features/attendance/controllers/attendance_controller.dart';
import 'package:fieldops_mobile/features/attendance/screens/checkin_flow_screen.dart';
import 'package:fieldops_mobile/features/copresence/my_presence_code_screen.dart';
import 'package:fieldops_mobile/features/copresence/presence_key_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

void main() {
  const me = '00000000-0000-0000-0000-000000000001';
  const other = '00000000-0000-0000-0000-000000000002';
  final key = base64Encode(utf8.encode('12345678901234567890'));
  late bool online;
  late PresenceKeyStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    online = true;
    store = PresenceKeyStore(MemoryKeyValue());
    final adapter = FakeAdapter((o) async {
      if (!online) throw DioException.connectionError(requestOptions: o, reason: 'offline');
      if (o.path.endsWith('/presence-key')) return (200, {'key': key, 'periodSeconds': 30, 'digits': 6});
      return (404, {'code': 'NOT_FOUND'});
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
    final api = Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
    Get.put(AuthController()).profile.value =
        api.client.serializers.deserializeWith(StaffProfileDto.serializer, profileJson(id: me));
  });
  tearDown(Get.reset);

  Widget app(Widget home) => GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('en', 'IN'),
        fallbackLocale: const Locale('en', 'IN'),
        home: home,
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('shows the code and keeps the key for later', (tester) async {
    await tester.pumpWidget(app(MyPresenceCodeScreen(store: store)));
    await settle(tester);
    expect(find.byType(QrImageView), findsOneWidget);
    expect((await store.read(me))?.key, key);
  });

  testWidgets('without internet the saved key still shows a code', (tester) async {
    online = false;
    await store.save(me, PresenceKey(key: key, periodSeconds: 30, digits: 6));
    await tester.pumpWidget(app(MyPresenceCodeScreen(store: store)));
    await settle(tester);
    expect(find.byType(QrImageView), findsOneWidget);
  });

  testWidgets('without internet or a key of their own: says so, then a retry works', (tester) async {
    online = false;
    await store.save(other, PresenceKey(key: key, periodSeconds: 30, digits: 6));
    await tester.pumpWidget(app(MyPresenceCodeScreen(store: store)));
    await settle(tester);
    expect(find.byType(QrImageView), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    online = true;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.byType(QrImageView), findsOneWidget);
  });

  group('retry after a failed punch', () {
    // Location is off, so the flow fails at once and offers a retry.
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter.baseflow.com/geolocator'),
        (call) async => call.method == 'isLocationServiceEnabled' ? false : null,
      );
      Get.put(VoiceGuide()).enabled.value = false;
      Get.put(AttendanceController());
    });

    Future<Object?> retry(WidgetTester tester, CheckInFlowScreen flow) async {
      Object? result = 'still open';
      await tester.pumpWidget(app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await Get.to<bool>(() => flow),
          child: const Text('open'),
        ),
      )));
      await tester.tap(find.text('open'));
      await settle(tester);
      await tester.tap(find.text('Try again'));
      await settle(tester);
      return result;
    }

    testWidgets("for a team member goes back to scan a fresh code", (tester) async {
      expect(await retry(tester, const CheckInFlowScreen(proxyStaffId: other, presenceCode: '123456')), true);
    });

    testWidgets('for oneself starts the same flow again', (tester) async {
      expect(await retry(tester, const CheckInFlowScreen()), 'still open');
    });
  });
}
