import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/core/services/voice_guide.dart';
import 'package:fieldops_mobile/features/attendance/controllers/attendance_controller.dart';
import 'package:fieldops_mobile/features/attendance/screens/checkin_flow_screen.dart';
import 'package:fieldops_mobile/features/spot_checks/spot_call.dart';
import 'package:fieldops_mobile/features/spot_checks/spot_check_alert_screen.dart';
import 'package:fieldops_mobile/features/spot_checks/spot_check_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

const _checkId = '00000000-0000-0000-0000-0000000000c1';
const _me = '00000000-0000-0000-0000-000000000001';

class _FakeCall implements SpotCall {
  void Function(SpotCallOpened call)? handler;
  SpotCallOpened? pending;
  String? token = 'phone-token';
  int silenced = 0, finished = 0, unregistered = 0;
  (String, DateTime, DateTime)? again;

  @override
  set onCall(void Function(SpotCallOpened call)? h) => handler = h;
  @override
  Future<String?> register() async => token;
  @override
  Future<void> unregister() async => unregistered++;
  @override
  Future<SpotCallOpened?> takePending() async => pending;
  @override
  Future<void> silence() async => silenced++;
  @override
  Future<void> done() async => finished++;
  @override
  Future<void> ringAgain(String id, DateTime at, DateTime until) async => again = (id, at, until);
}

void main() {
  late _FakeCall call;
  late FakeAdapter adapter;
  late List<Map<String, Object?>> waiting;
  late DateTime due;

  Map<String, Object?> check({bool snoozed = false}) => {
        'id': _checkId,
        'staffId': _me,
        'wardId': null,
        'date': '2026-12-15',
        'trigger': 'SENIOR_MANUAL',
        'initiatedById': null,
        'reason': null,
        'status': snoozed ? 'SNOOZED' : 'NOTIFIED',
        'notifiedAt': '2026-12-15T08:00:00.000Z',
        'dueAt': due.toIso8601String(),
        'snoozed': snoozed,
        'respondedAt': null,
        'inGeofence': null,
        'faceScore': null,
        'escalatedAt': null,
        'version': 1,
      };

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Location off: the answer flow stops at once instead of opening a camera.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/geolocator'),
      (c) async => c.method == 'isLocationServiceEnabled' ? false : null,
    );
    call = _FakeCall();
    due = DateTime.now().toUtc().add(const Duration(minutes: 9));
    waiting = [check()];
    adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/spot-checks/mine')) return (200, waiting);
      if (o.path.endsWith('/snooze')) return (200, check(snoozed: true));
      if (o.path.endsWith('/push-token')) return (204, null);
      return (503, {'code': 'SERVICE_UNAVAILABLE'});
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
    final api = Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
    Get.put(AuthController()).profile.value =
        api.client.serializers.deserializeWith(StaffProfileDto.serializer, profileJson(id: _me));
    Get.put(VoiceGuide()).enabled.value = false;
    Get.put(AttendanceController());
  });
  tearDown(Get.reset);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<SpotCheckController> start(WidgetTester tester) async {
    await tester.pumpWidget(GetMaterialApp(
      translations: AppTranslations(),
      locale: const Locale('en', 'IN'),
      fallbackLocale: const Locale('en', 'IN'),
      initialRoute: '/home',
      getPages: [GetPage(name: '/home', page: () => const Scaffold(body: Text('home')))],
    ));
    final controller = Get.put(SpotCheckController(call: call));
    await settle(tester);
    return controller;
  }

  Future<void> close(WidgetTester tester) async {
    await Get.delete<SpotCheckController>();
    await tester.pumpWidget(const SizedBox());
  }

  Iterable<RequestOptions> sent(String method) =>
      adapter.requests.where((r) => r.path.endsWith('/push-token') && r.method == method);

  testWidgets('registers the phone after sign-in and forgets it at sign-out', (tester) async {
    final controller = await start(tester);
    expect(sent('PUT').single.data, {'token': 'phone-token', 'platform': 'ANDROID'});
    unawaited(controller.forgetPhone());
    await settle(tester);
    expect(sent('DELETE').single.data, {'token': 'phone-token'});
    expect(call.unregistered, 1);
    await close(tester);
  });

  testWidgets('a build without push settings registers nothing', (tester) async {
    call.token = null;
    await start(tester);
    expect(sent('PUT'), isEmpty);
    await close(tester);
  });

  testWidgets('a ringing check that started the app opens the alert', (tester) async {
    call.pending = (id: _checkId, answer: false);
    await start(tester);
    expect(find.byType(SpotCheckAlertScreen), findsOneWidget);
    expect(call.silenced, 0, reason: 'it keeps ringing until the worker acts');
    await tester.tap(find.text('Answer now'));
    await settle(tester);
    expect(find.byType(CheckInFlowScreen), findsOneWidget);
    expect(call.silenced, greaterThan(0));
    await close(tester);
  });

  testWidgets('Answer on the ringing alert goes straight to the check', (tester) async {
    await start(tester);
    call.handler!((id: _checkId, answer: true));
    await settle(tester);
    expect(find.byType(SpotCheckAlertScreen), findsNothing);
    expect(find.byType(CheckInFlowScreen), findsOneWidget);
    await close(tester);
  });

  testWidgets('Answer on the notification also works with the alert already open', (tester) async {
    await start(tester);
    call.handler!((id: _checkId, answer: false));
    await settle(tester);
    expect(find.byType(SpotCheckAlertScreen), findsOneWidget);
    call.handler!((id: _checkId, answer: true));
    await settle(tester);
    expect(find.byType(CheckInFlowScreen), findsOneWidget);
    await close(tester);
  });

  testWidgets('a snooze rings again with ten minutes left', (tester) async {
    await start(tester);
    call.handler!((id: _checkId, answer: false));
    await settle(tester);
    await tester.tap(find.textContaining('Wait 10 minutes'));
    await settle(tester);
    expect(find.byType(SpotCheckAlertScreen), findsNothing);
    expect(call.again?.$1, _checkId);
    expect(call.again?.$2.difference(due).inSeconds.abs(), lessThan(2));
    expect(call.again?.$3.difference(due).inMinutes, 10);
    expect(call.silenced, greaterThan(0));
    expect(call.finished, 1, reason: 'the lock screen covers the app again');
    await close(tester);
  });

  testWidgets('a check that is already closed only stops the ringing', (tester) async {
    waiting = [];
    await start(tester);
    call.handler!((id: _checkId, answer: false));
    await settle(tester);
    expect(find.byType(SpotCheckAlertScreen), findsNothing);
    expect(call.silenced, greaterThan(0));
    expect(call.finished, 1);
    await close(tester);
  });

  test('a snoozed check stays quiet until ten minutes are left', () {
    final api = Get.find<ApiService>();
    final dto = api.client.serializers.deserializeWith(SpotCheckDto.serializer, check(snoozed: true))!;
    expect(SpotCheckController.isQuiet(dto, due.subtract(const Duration(minutes: 11))), isTrue);
    expect(SpotCheckController.isQuiet(dto, due.subtract(const Duration(minutes: 9))), isFalse);
  });
}
