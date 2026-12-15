import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/controllers/locale_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/core/services/location_ping_service.dart';
import 'package:fieldops_mobile/core/services/voice_guide.dart';
import 'package:fieldops_mobile/features/attendance/attendance_rules.dart';
import 'package:fieldops_mobile/features/privacy/privacy_controller.dart';
import 'package:fieldops_mobile/features/privacy/privacy_notice_screen.dart';
import 'package:fieldops_mobile/features/privacy/tracking_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

const _me = '00000000-0000-0000-0000-000000000001';

Map<String, Object?> _state(String status, {int version = 1}) => {
      'staffId': _me,
      'status': status,
      'needsAnswer': status == 'NONE',
      'hasConsent': status == 'ACCEPTED',
      'currentVersion': version,
      'answeredVersion': status == 'NONE' ? null : version,
      'method': status == 'NONE' ? null : 'APP',
      'paperRef': null,
      'decidedAt': status == 'NONE' ? null : '2026-12-14T06:00:00.000Z',
    };

Map<String, Object?> _notice() => {
      'version': 1,
      'publishedOn': '2026-12-14',
      'contactName': null,
      'contactPhone': null,
      'contactEmail': null,
      'texts': [
        for (final l in ['mr', 'hi', 'en', 'kn'])
          {
            'language': l,
            'title': 'Title $l',
            'sections': [
              {'key': 'what', 'heading': 'Heading $l', 'body': 'Body $l'},
            ],
            'consent': 'Consent $l',
          },
      ],
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAdapter adapter;
  late String stored;
  var online = true;
  var version = 1;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    stored = 'NONE';
    online = true;
    version = 1;
    adapter = FakeAdapter((o) async {
      if (!online) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
      if (o.path.endsWith('/public/privacy-notice')) return (200, _notice());
      if (o.path.endsWith('/privacy/consents/me')) {
        if (o.method == 'POST') stored = (o.data as Map)['decision'] as String;
        return (200, _state(stored, version: version));
      }
      return (503, {'code': 'SERVICE_UNAVAILABLE'});
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
    final api = Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
    Get.put(LocaleController()).currentLocale.value = const Locale('en', 'IN');
    Get.put(VoiceGuide());
    final auth = Get.put(AuthController());
    auth.profile.value = api.client.serializers
        .deserializeWith(StaffProfileDto.serializer, profileJson(id: _me));
  });

  tearDown(() {
    LocationPingService().tracking.value = false;
    Get.reset();
  });

  Widget app(Widget home, {String lang = 'en'}) => GetMaterialApp(
        translations: AppTranslations(),
        locale: Locale(lang, 'IN'),
        fallbackLocale: const Locale('en', 'IN'),
        home: home,
      );

  /// Enough frames for a fake request, a dialog or a snackbar to come and go
  /// (a spinner never settles, so pumpAndSettle could wait forever).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Iterable<Map> answers() => adapter.requests
      .where((r) => r.method == 'POST' && r.path.endsWith('/privacy/consents/me'))
      .map((r) => r.data as Map);

  test('asks until answered, and knows a no from an unknown answer', () async {
    final privacy = Get.put(PrivacyController());
    expect(privacy.mustAnswer, isFalse);
    expect(privacy.mayCheckIn, isTrue);
    await privacy.load();
    expect(privacy.mustAnswer, isTrue);

    stored = 'DECLINED';
    await privacy.load();
    expect(privacy.mustAnswer, isFalse);
    expect(privacy.mayCheckIn, isFalse);
  });

  test('office staff are tracked only after accepting the notice that says so', () async {
    final auth = Get.find<AuthController>();
    final privacy = Get.put(PrivacyController());
    stored = 'ACCEPTED';
    expect(await privacy.mayTrack(), isTrue); // a field worker, under either notice
    auth.profile.value = auth.profile.value!.rebuild((b) => b..role = StaffProfileDtoRoleEnum.OFFICE_STAFF);
    expect(await privacy.mayTrack(), isFalse); // version 1 promised no tracking
    version = 2;
    await privacy.load();
    expect(await privacy.mayTrack(), isTrue);
    stored = 'WITHDRAWN';
    await privacy.load();
    expect(await privacy.mayTrack(), isFalse);
  });

  test('offline, the last known answer still holds', () async {
    stored = 'DECLINED';
    await Get.put(PrivacyController()).load();
    Get.delete<PrivacyController>();

    online = false;
    final restarted = Get.put(PrivacyController());
    await restarted.load();
    expect(restarted.mayCheckIn, isFalse);
  });

  test('a retry after a lost connection is the same answer', () async {
    final privacy = Get.put(PrivacyController());
    await privacy.loadNotice();
    online = false;
    await expectLater(
      privacy.answer(AnswerPrivacyNoticeDtoDecisionEnum.ACCEPTED, 'mr'),
      throwsA(anything),
    );
    online = true;
    await privacy.answer(AnswerPrivacyNoticeDtoDecisionEnum.ACCEPTED, 'mr');
    expect(privacy.state.value!.hasConsent, isTrue);
    expect(answers(), hasLength(2));
    expect(answers().map((a) => a['clientUuid']).toSet(), hasLength(1));
    expect(answers().last, containsPair('language', 'mr'));
  });

  testWidgets('the gate offers both answers and sends the one tapped', (tester) async {
    final privacy = Get.put(PrivacyController());
    await tester.runAsync(privacy.load);
    await tester.pumpWidget(app(const PrivacyNoticeScreen(gate: true)));
    await settle(tester);
    expect(find.text('Title en'), findsOneWidget);
    expect(find.text('Consent en'), findsOneWidget);

    final refuse = find.text('I do not agree');
    await tester.scrollUntilVisible(refuse, 200);
    expect(find.text('I agree'), findsOneWidget);
    await tester.tap(refuse);
    await settle(tester);
    expect(answers().single, containsPair('decision', 'DECLINED'));
    expect(privacy.mayCheckIn, isFalse);
  });

  testWidgets('withdrawing asks first', (tester) async {
    stored = 'ACCEPTED';
    final privacy = Get.put(PrivacyController());
    await tester.runAsync(privacy.load);
    await tester.pumpWidget(app(const PrivacyNoticeScreen()));
    await settle(tester);
    final withdraw = find.text('Withdraw consent');
    await tester.scrollUntilVisible(withdraw, 200);
    await tester.tap(withdraw);
    await settle(tester);
    expect(answers(), isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Withdraw consent'));
    await settle(tester);
    expect(answers().single, containsPair('decision', 'WITHDRAWN'));
  });

  for (final lang in ['mr', 'hi', 'en', 'kn']) {
    testWidgets('the tracking banner shows only while tracking, and fits in $lang', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const Scaffold(body: TrackingBanner()), lang: lang));
      expect(find.byIcon(Icons.my_location), findsNothing);
      LocationPingService().tracking.value = true;
      await tester.pump();
      expect(find.byIcon(Icons.my_location), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('every privacy and tracking text exists in all four languages', () {
    final tables = AppTranslations().keys;
    final keys = tables['en']!.keys.where((k) => k.startsWith('privacy') || (k.startsWith('tracking_') && k != 'tracking_id'));
    expect(keys, isNotEmpty);
    for (final lang in ['mr', 'hi', 'kn']) {
      expect(keys.where((k) => !tables[lang]!.containsKey(k)), isEmpty, reason: lang);
    }
  });

  group('tracking window', () {
    final checkin = DateTime.utc(2026, 12, 14, 0, 30);

    test('ends an hour after the shift, or after a working day when the shift is unknown', () {
      expect(AttendanceRules.trackingUntil(checkin, DateTime.utc(2026, 12, 14, 8, 30)),
          DateTime.utc(2026, 12, 14, 9, 30));
      expect(AttendanceRules.trackingUntil(checkin, null), DateTime.utc(2026, 12, 14, 9, 30));
    });

    test('nothing is recorded off shift, after the end, or with an unknown end', () {
      bool at(DateTime now, {bool active = true, int? until}) =>
          trackingAllowed(active: active, untilMs: until, now: now);
      final until = checkin.millisecondsSinceEpoch;
      expect(at(checkin.subtract(const Duration(minutes: 1)), until: until), isTrue);
      expect(at(checkin, until: until), isFalse);
      expect(at(checkin.subtract(const Duration(minutes: 1)), active: false, until: until), isFalse);
      expect(at(checkin), isFalse);
    });
  });
}
