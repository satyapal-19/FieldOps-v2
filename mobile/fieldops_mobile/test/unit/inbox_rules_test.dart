import 'package:fieldops_api/fieldops_api.dart';
import 'package:fieldops_mobile/features/inbox/inbox_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  NotificationDto msg(NotificationDtoKindEnum kind, String? refType) => NotificationDto((b) => b
    ..id = '00000000-0000-0000-0000-0000000000a1'
    ..kind = kind
    ..priority = NotificationDtoPriorityEnum.NORMAL
    ..title = 't'
    ..refType = refType
    ..createdAt = DateTime.utc(2026, 12, 19));

  test('alerts and shift notices pop up; other messages wait in the inbox', () {
    expect(InboxController.announces(msg(NotificationDtoKindEnum.ALERT, 'OUT_OF_ZONE')), isTrue);
    for (final ref in ['SHIFT_IN', 'SHIFT_OUT', 'SHIFT_CHANGE']) {
      expect(InboxController.announces(msg(NotificationDtoKindEnum.SYSTEM, ref)), isTrue, reason: ref);
    }
    expect(InboxController.announces(msg(NotificationDtoKindEnum.SYSTEM, 'STAFF')), isFalse);
    expect(InboxController.announces(msg(NotificationDtoKindEnum.TASK, null)), isFalse);
  });
}
