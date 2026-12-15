import 'package:dio/dio.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/core/api/api_service.dart';
import 'package:fieldops_mobile/core/api/session_store.dart';
import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:fieldops_mobile/core/localization/app_translations.dart';
import 'package:fieldops_mobile/features/inbox/inbox_controller.dart';
import 'package:fieldops_mobile/features/inbox/inbox_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';

void main() {
  late FakeAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/notifications/read')) return (200, {'marked': 1});
      if (o.path.endsWith('/notifications')) {
        return (200, {
          'unreadCount': 1,
          'items': [
            {
              'id': '00000000-0000-0000-0000-0000000000a1',
              'kind': 'ALERT',
              'priority': 'NORMAL',
              'title': 'You are outside your work area',
              'titleMr': 'तुम्ही तुमच्या कार्यक्षेत्राबाहेर आहात',
              'body': 'You left Test Head Office at 11:20.',
              'bodyMr': null,
              'refType': 'OUT_OF_ZONE',
              'refId': '00000000-0000-0000-0000-0000000000b1',
              'createdAt': '2026-12-15T05:50:00.000Z',
              'readAt': null,
            },
          ],
        });
      }
      return (503, {'code': 'SERVICE_UNAVAILABLE'});
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
    final api = Get.put(ApiService(storage: MemoryKeyValue(), baseUrl: 'http://api.test', dioOverride: dio));
    Get.put(AuthController()).profile.value =
        api.client.serializers.deserializeWith(StaffProfileDto.serializer, profileJson());
  });
  tearDown(Get.reset);

  Future<void> settle(WidgetTester tester, [int tenths = 10]) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('shows a leaving alert once, counts it, and marks it read when opened', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      translations: AppTranslations(),
      locale: const Locale('en', 'IN'),
      fallbackLocale: const Locale('en', 'IN'),
      home: const Scaffold(body: SizedBox()),
    ));
    final inbox = Get.put(InboxController());
    await settle(tester);
    expect(find.text('You are outside your work area'), findsOneWidget);
    expect(inbox.unread.value, 1);

    await settle(tester, 130); // The message leaves the screen by itself.
    expect(find.text('You are outside your work area'), findsNothing);
    await tester.runAsync(inbox.load);
    await settle(tester);
    expect(find.text('You are outside your work area'), findsNothing);

    Get.to<void>(() => const InboxScreen());
    await settle(tester);
    expect(find.textContaining('You left Test Head Office at 11:20.'), findsOneWidget);
    expect(adapter.requests.any((r) => r.path.endsWith('/notifications/read')), isTrue);
    expect(inbox.unread.value, 0);

    await Get.delete<InboxController>(force: true);
    await tester.pumpWidget(const SizedBox());
  });
}
