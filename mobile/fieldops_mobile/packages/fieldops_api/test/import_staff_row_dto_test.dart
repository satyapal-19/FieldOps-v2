import 'package:test/test.dart';
import 'package:fieldops_api/fieldops_api.dart';

// tests for ImportStaffRowDto
void main() {
  final instance = ImportStaffRowDtoBuilder();
  // TODO add properties to the builder and call build()

  group(ImportStaffRowDto, () {
    // String employeeCode
    test('to test the property `employeeCode`', () async {
      // TODO
    });

    // String fullName
    test('to test the property `fullName`', () async {
      // TODO
    });

    // String fullNameMr
    test('to test the property `fullNameMr`', () async {
      // TODO
    });

    // String phone
    test('to test the property `phone`', () async {
      // TODO
    });

    // ADMIN, WARD_INSPECTOR, INSPECTOR, WORKER or OFFICE_STAFF
    // String role
    test('to test the property `role`', () async {
      // TODO
    });

    // Required for WARD_INSPECTOR, INSPECTOR, WORKER
    // String wardCode
    test('to test the property `wardCode`', () async {
      // TODO
    });

    // Required for OFFICE_STAFF
    // String officeCode
    test('to test the property `officeCode`', () async {
      // TODO
    });

    // Line manager's employee code: an existing person or one earlier in this import
    // String reportsToCode
    test('to test the property `reportsToCode`', () async {
      // TODO
    });

    // String department
    test('to test the property `department`', () async {
      // TODO
    });

    // String shiftStart
    test('to test the property `shiftStart`', () async {
      // TODO
    });

    // String shiftEnd
    test('to test the property `shiftEnd`', () async {
      // TODO
    });

    // Web roles only (ADMIN, WARD_INSPECTOR, OFFICE_STAFF). Delete the file after importing.
    // String initialPassword
    test('to test the property `initialPassword`', () async {
      // TODO
    });

  });
}
