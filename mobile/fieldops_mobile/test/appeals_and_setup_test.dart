import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_failure.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/core/outbox/outbox.dart';
import 'package:fieldops_mobile/core/outbox/outbox_service.dart';
import 'package:fieldops_mobile/features/appeals/appeal_rules.dart';
import 'package:fieldops_mobile/features/appeals/appeal_screen.dart';
import 'package:fieldops_mobile/features/appeals/appeals_controller.dart';
import 'package:fieldops_mobile/features/appeals/review_appeals_screen.dart';
import 'package:fieldops_mobile/features/setup/phone_setup.dart';
import 'package:fieldops_mobile/features/setup/phone_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

const _worker = '00000000-0000-0000-0000-0000000000aa';

Map<String, Object?> _request({bool overdue = true}) => {
      'id': '00000000-0000-0000-0000-0000000000f1',
      'staffId': _worker,
      'status': 'PENDING',
      'reviewedById': null,
      'reviewedAt': null,
      'reviewNote': null,
      'version': 3,
      'createdAt': '2026-12-13T01:00:00.000Z',
      'attendanceDate': '2026-12-13',
      'reasonType': 'FACE_NOT_MATCHED',
      'explanation': '06:25 check-in: the face did not match',
      'dueAt': '2026-12-14T01:00:00.000Z',
      'isOverdue': overdue,
      'escalatedAt': null,
    };

class _FakePhone implements PhoneSettings {
  String make;
  bool battery = false;
  bool always = false;
  int makerOpened = 0;
  _FakePhone(this.make);

  @override
  Future<String?> maker() async => make;
  @override
  Future<bool> batteryUnrestricted() async => battery;
  @override
  Future<bool> locationAlways() async => always;
  @override
  Future<void> askBattery() async => battery = true;
  @override
  Future<void> askLocationAlways() async => always = true;
  bool ring = false;
  @override
  Future<bool> canRing() async => ring;
  @override
  Future<void> askRing() async => ring = true;
  @override
  Future<void> openMakerSettings() async => makerOpened++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeAdapter adapter;
  late MemoryOutboxStore store;
  var online = true;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    online = true;
    adapter = FakeAdapter((o) async {
      if (!online) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
      if (o.path.endsWith('/review')) return (200, {..._request(), 'status': 'REJECTED'});
      if (o.path.endsWith('/regularizations')) {
        return o.method == 'POST'
            ? (201, _request(overdue: false))
            : (200, {'items': [_request()], 'page': 1, 'pageSize': 100, 'total': 1});
      }
      if (o.path.endsWith('/staff')) {
        return (200, {'items': [profileJson(id: _worker)], 'page': 1, 'pageSize': 100, 'total': 1});
      }
      return (503, {'code': 'SERVICE_UNAVAILABLE'});
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
    final api = Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
    store = MemoryOutboxStore();
    Get.put(AuthController()).profile.value = api.client.serializers
        .deserializeWith(StaffProfileDto.serializer, {...profileJson(), 'role': 'INSPECTOR'});
  });
  tearDown(Get.reset);

  Widget app(Widget home, {String lang = 'en'}) => GetMaterialApp(
        translations: AppTranslations(),
        locale: Locale(lang, 'IN'),
        fallbackLocale: const Locale('en', 'IN'),
        home: home,
      );
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  test('the failure decides the reason, and settled days have nothing to appeal', () {
    const face = CreateRegularizationDtoReasonTypeEnum.FACE_NOT_MATCHED;
    const gps = CreateRegularizationDtoReasonTypeEnum.GPS_FAILED;
    expect(AppealRules.reasonFor('FACE_MISMATCH'), face);
    expect(AppealRules.reasonFor('FACE_NOT_ENROLLED'), face);
    expect(AppealRules.reasonFor(ApiCodes.faceCaptureFailed), face);
    expect(AppealRules.reasonFor('LOCATION_TOO_INACCURATE'), gps);
    expect(AppealRules.reasonFor('OUTSIDE_GEOFENCE'), gps);
    expect(AppealRules.reasonFor(ApiCodes.network), CreateRegularizationDtoReasonTypeEnum.OUT_OF_NETWORK);
    expect(AppealRules.reasonFor('NO_ASSIGNMENT'), CreateRegularizationDtoReasonTypeEnum.OTHER);
    expect(AppealRules.canAppeal('FACE_MISMATCH'), isTrue);
    expect(AppealRules.canAppeal('ALREADY_CHECKED_IN'), isFalse);
    expect(AppealRules.canAppeal(null), isFalse);
  });

  group('appeal', () {
    const screen = AppealScreen(
      failure: ApiFailure(code: 'FACE_MISMATCH'),
      checkOut: false,
      date: '2026-12-14',
    );

    testWidgets('sends the reason and what happened without any typing', (tester) async {
      await tester.pumpWidget(app(screen));
      await tester.tap(find.text('Send request'));
      await settle(tester);
      final body = adapter.requests.singleWhere((r) => r.method == 'POST').data as Map;
      expect(body['attendanceDate'], '2026-12-14');
      expect(body['reasonType'], 'FACE_NOT_MATCHED');
      expect((body['explanation'] as String).length, greaterThanOrEqualTo(AppealRules.minExplanation));
      expect(find.text('Request sent'), findsOneWidget);
    });

    testWidgets('without a network it is kept and sent later, as the same request', (tester) async {
      final outbox = Get.put(OutboxService(store));
      online = false;
      await tester.pumpWidget(app(screen));
      await tester.tap(find.text('Send request'));
      await settle(tester);
      expect(store.rows.single.kind, OutboxKind.appeal);
      final tried = adapter.requests.firstWhere((r) => r.method == 'POST').data as Map;
      expect(store.rows.single.clientUuid, tried['clientUuid']);
      expect(find.textContaining('Request saved'), findsOneWidget);
      outbox.onClose();
    });
  });

  testWidgets('a supervisor sees the overdue request, and must give a reason to reject', (tester) async {
    Get.put(AppealsController());
    await tester.pumpWidget(app(const ReviewAppealsScreen()));
    await settle(tester);
    expect(find.text('Test Worker (SMK-0001)'), findsOneWidget);
    expect(find.textContaining('Overdue since'), findsOneWidget);

    await tester.tap(find.text('Reject'));
    await settle(tester);
    final confirm = find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Not at the site');
    await tester.pump();
    await tester.tap(confirm);
    await settle(tester);
    final sent = adapter.requests.singleWhere((r) => r.path.endsWith('/review')).data as Map;
    expect(sent, {'expectedVersion': 3, 'decision': 'REJECTED', 'note': 'Not at the site'});
  });

  group('phone setup', () {
    test('knows which makers have their own battery manager', () {
      expect(PhoneMaker.of('Xiaomi'), PhoneMaker.xiaomi);
      expect(PhoneMaker.of('POCO'), PhoneMaker.xiaomi);
      expect(PhoneMaker.of('vivo'), PhoneMaker.vivo);
      expect(PhoneMaker.of('realme'), PhoneMaker.oppo);
      expect(PhoneMaker.of('samsung'), PhoneMaker.samsung);
      expect(PhoneMaker.of('Google'), PhoneMaker.other);
      expect(PhoneMaker.of(null), PhoneMaker.other);
    });

    testWidgets('each step turns green, and the maker step needs the worker to confirm', (tester) async {
      final phone = _FakePhone('Xiaomi');
      final setup = Get.put(PhoneSetupController(settings: phone));
      await tester.pumpWidget(app(const PhoneSetupScreen()));
      await settle(tester);
      expect(setup.incomplete, isTrue);

      await tester.tap(find.text('Open setting').first);
      await settle(tester);
      expect(setup.locationOk.value, isTrue);
      await tester.tap(find.text('Open setting').first);
      await settle(tester);
      expect(setup.batteryOk.value, isTrue);
      await tester.tap(find.text('Open setting').first);
      await settle(tester);
      expect(setup.ringOk.value, isTrue);
      expect(setup.incomplete, isTrue);

      // The maker step is the last one, below the others.
      await tester.scrollUntilVisible(find.textContaining('Autostart'), 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await settle(tester);
      await tester.tap(find.byType(CheckboxListTile));
      await settle(tester);
      expect(setup.incomplete, isFalse);
    });

    test('a phone without a maker step is done after the three Android settings', () async {
      final phone = _FakePhone('Google')
        ..battery = true
        ..always = true;
      final setup = Get.put(PhoneSetupController(settings: phone));
      await setup.check();
      expect(setup.incomplete, isTrue, reason: 'spot checks cannot ring yet');
      phone.ring = true;
      await setup.check();
      expect(setup.incomplete, isFalse);
    });
  });

  for (final lang in ['mr', 'hi', 'en', 'kn']) {
    testWidgets('both screens fit a small phone in $lang', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Get.put(PhoneSetupController(settings: _FakePhone('realme')));
      await tester.pumpWidget(app(const PhoneSetupScreen(), lang: lang));
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(
        const AppealScreen(failure: ApiFailure(code: 'OUTSIDE_GEOFENCE'), checkOut: true, date: '2026-12-14'),
        lang: lang,
      ));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }

  test('every new text exists in all four languages', () {
    final tables = AppTranslations().keys;
    final keys = tables['en']!
        .keys
        .where((k) => k.startsWith('appeal') || k.startsWith('setup_') || k.startsWith('fix_') || k.startsWith('spot_check_'));
    for (final lang in ['mr', 'hi', 'kn']) {
      expect(keys.where((k) => !tables[lang]!.containsKey(k)), isEmpty, reason: lang);
    }
  });
}
