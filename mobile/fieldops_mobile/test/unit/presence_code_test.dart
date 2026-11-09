import 'dart:convert';

import 'package:fieldops_mobile/features/copresence/presence_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PresenceCode', () {
    // RFC 6238 appendix B, SHA-1: its shared secret, at the times the RFC lists.
    final key = utf8.encode('12345678901234567890');

    test('matches the RFC 6238 vectors, cut to six digits', () {
      expect(PresenceCode.forWindow(key, 59 ~/ 30, 6), '287082');
      expect(PresenceCode.forWindow(key, 1111111109 ~/ 30, 6), '081804');
      expect(PresenceCode.forWindow(key, 1234567890 ~/ 30, 6), '005924');
    });

    test('keeps leading zeros', () {
      expect(PresenceCode.forWindow(key, 1234567890 ~/ 30, 6), hasLength(6));
    });

    test('splits time into windows', () {
      expect(PresenceCode.windowAt(DateTime.utc(1970, 1, 1, 0, 0, 59), 30), 1);
      expect(PresenceCode.windowAt(DateTime.utc(1970, 1, 1, 0, 1, 0), 30), 2);
    });
  });
}
