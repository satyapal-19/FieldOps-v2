import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// The rolling co-presence code: TOTP (HMAC-SHA1 of the time window, dynamic
/// truncation), the same arithmetic as the server's `copresence.policy.ts`.
class PresenceCode {
  PresenceCode._();

  static int windowAt(DateTime at, int periodSeconds) =>
      at.millisecondsSinceEpoch ~/ 1000 ~/ periodSeconds;

  static String forWindow(List<int> key, int window, int digits) {
    final counter = ByteData(8)..setUint64(0, window);
    final mac = Hmac(sha1, key).convert(counter.buffer.asUint8List()).bytes;
    final offset = mac[mac.length - 1] & 0x0f;
    final value = ByteData.sublistView(Uint8List.fromList(mac), offset, offset + 4).getUint32(0) & 0x7fffffff;
    var modulus = 1;
    for (var i = 0; i < digits; i++) {
      modulus *= 10;
    }
    return (value % modulus).toString().padLeft(digits, '0');
  }

  static List<int> decodeKey(String base64Key) => base64Decode(base64Key);
}
