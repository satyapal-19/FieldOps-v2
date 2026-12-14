import 'package:test/test.dart';
import 'package:fieldops_api/fieldops_api.dart';

// tests for ImportStaffRowResultDto
void main() {
  final instance = ImportStaffRowResultDtoBuilder();
  // TODO add properties to the builder and call build()

  group(ImportStaffRowResultDto, () {
    // 1-based data row in the request (header not counted)
    // num row
    test('to test the property `row`', () async {
      // TODO
    });

    // String employeeCode
    test('to test the property `employeeCode`', () async {
      // TODO
    });

    // EXISTS: that employee code is already on file (left unchanged)
    // String status
    test('to test the property `status`', () async {
      // TODO
    });

    // Error code when FAILED
    // String code
    test('to test the property `code`', () async {
      // TODO
    });

    // Why the row failed (English)
    // String reason
    test('to test the property `reason`', () async {
      // TODO
    });

    // String staffId
    test('to test the property `staffId`', () async {
      // TODO
    });

  });
}
