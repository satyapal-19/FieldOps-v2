import 'package:fieldops_mobile/core/services/gps_accuracy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a normal accuracy is sent as it is', () {
    expect(sendableAccuracy(12.5), 12.5);
  });

  test('an unknown accuracy is left out, never sent as 0', () {
    for (final unknown in [null, 0.0, -1.0, double.nan, double.infinity]) {
      expect(sendableAccuracy(unknown), isNull);
    }
  });

  test('a very coarse accuracy is capped at what the server takes', () {
    expect(sendableAccuracy(2500000), 100000);
  });

  test('a live ping is recorded only within 50 m', () {
    for (final ok in [3.0, 49.9, 50.0]) {
      expect(livePingAccurate(ok), isTrue, reason: '$ok');
    }
    for (final bad in [50.1, 120.0, null, 0.0, -1.0, double.nan, double.infinity]) {
      expect(livePingAccurate(bad), isFalse, reason: '$bad');
    }
  });
}
