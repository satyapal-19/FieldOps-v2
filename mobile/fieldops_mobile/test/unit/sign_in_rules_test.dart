import 'package:fieldops_mobile/core/controllers/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the sign-in code is asked again only after an app update', () {
    expect(AuthController.signInAgainAfterUpdate(12, 12), isFalse);
    expect(AuthController.signInAgainAfterUpdate(11, 12), isTrue);
    // Signed in before the version was recorded: this is the update that adds it.
    expect(AuthController.signInAgainAfterUpdate(null, 12), isTrue);
  });
}
