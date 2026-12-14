import 'package:test/test.dart';
import 'package:fieldops_api/fieldops_api.dart';

// tests for RegisterWorkerDto
void main() {
  final instance = RegisterWorkerDtoBuilder();
  // TODO add properties to the builder and call build()

  group(RegisterWorkerDto, () {
    // 2-20 letters, digits or hyphens; stored upper-case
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

    // Indian mobile; the worker signs in with it
    // String phone
    test('to test the property `phone`', () async {
      // TODO
    });

    // Defaults to the inspector's
    // String department
    test('to test the property `department`', () async {
      // TODO
    });

    // IST HH:MM; defaults to the inspector's
    // String shiftStart
    test('to test the property `shiftStart`', () async {
      // TODO
    });

    // IST HH:MM; defaults to the inspector's
    // String shiftEnd
    test('to test the property `shiftEnd`', () async {
      // TODO
    });

    // Ward inspectors: whose squad the worker joins. Inspectors leave it out.
    // String inspectorId
    test('to test the property `inspectorId`', () async {
      // TODO
    });

  });
}
