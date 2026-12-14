//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_staff_row_dto.g.dart';

/// ImportStaffRowDto
///
/// Properties:
/// * [employeeCode] 
/// * [fullName] 
/// * [fullNameMr] 
/// * [phone] 
/// * [role] - ADMIN, WARD_INSPECTOR, INSPECTOR, WORKER or OFFICE_STAFF
/// * [wardCode] - Required for WARD_INSPECTOR, INSPECTOR, WORKER
/// * [officeCode] - Required for OFFICE_STAFF
/// * [reportsToCode] - Line manager's employee code: an existing person or one earlier in this import
/// * [department] 
/// * [shiftStart] 
/// * [shiftEnd] 
/// * [initialPassword] - Web roles only (ADMIN, WARD_INSPECTOR, OFFICE_STAFF). Delete the file after importing.
@BuiltValue()
abstract class ImportStaffRowDto implements Built<ImportStaffRowDto, ImportStaffRowDtoBuilder> {
  @BuiltValueField(wireName: r'employeeCode')
  String get employeeCode;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'fullNameMr')
  String? get fullNameMr;

  @BuiltValueField(wireName: r'phone')
  String get phone;

  /// ADMIN, WARD_INSPECTOR, INSPECTOR, WORKER or OFFICE_STAFF
  @BuiltValueField(wireName: r'role')
  String get role;

  /// Required for WARD_INSPECTOR, INSPECTOR, WORKER
  @BuiltValueField(wireName: r'wardCode')
  String? get wardCode;

  /// Required for OFFICE_STAFF
  @BuiltValueField(wireName: r'officeCode')
  String? get officeCode;

  /// Line manager's employee code: an existing person or one earlier in this import
  @BuiltValueField(wireName: r'reportsToCode')
  String? get reportsToCode;

  @BuiltValueField(wireName: r'department')
  String? get department;

  @BuiltValueField(wireName: r'shiftStart')
  String? get shiftStart;

  @BuiltValueField(wireName: r'shiftEnd')
  String? get shiftEnd;

  /// Web roles only (ADMIN, WARD_INSPECTOR, OFFICE_STAFF). Delete the file after importing.
  @BuiltValueField(wireName: r'initialPassword')
  String? get initialPassword;

  ImportStaffRowDto._();

  factory ImportStaffRowDto([void updates(ImportStaffRowDtoBuilder b)]) = _$ImportStaffRowDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportStaffRowDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportStaffRowDto> get serializer => _$ImportStaffRowDtoSerializer();
}

class _$ImportStaffRowDtoSerializer implements PrimitiveSerializer<ImportStaffRowDto> {
  @override
  final Iterable<Type> types = const [ImportStaffRowDto, _$ImportStaffRowDto];

  @override
  final String wireName = r'ImportStaffRowDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportStaffRowDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'employeeCode';
    yield serializers.serialize(
      object.employeeCode,
      specifiedType: const FullType(String),
    );
    yield r'fullName';
    yield serializers.serialize(
      object.fullName,
      specifiedType: const FullType(String),
    );
    if (object.fullNameMr != null) {
      yield r'fullNameMr';
      yield serializers.serialize(
        object.fullNameMr,
        specifiedType: const FullType(String),
      );
    }
    yield r'phone';
    yield serializers.serialize(
      object.phone,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(String),
    );
    if (object.wardCode != null) {
      yield r'wardCode';
      yield serializers.serialize(
        object.wardCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.officeCode != null) {
      yield r'officeCode';
      yield serializers.serialize(
        object.officeCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.reportsToCode != null) {
      yield r'reportsToCode';
      yield serializers.serialize(
        object.reportsToCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.department != null) {
      yield r'department';
      yield serializers.serialize(
        object.department,
        specifiedType: const FullType(String),
      );
    }
    if (object.shiftStart != null) {
      yield r'shiftStart';
      yield serializers.serialize(
        object.shiftStart,
        specifiedType: const FullType(String),
      );
    }
    if (object.shiftEnd != null) {
      yield r'shiftEnd';
      yield serializers.serialize(
        object.shiftEnd,
        specifiedType: const FullType(String),
      );
    }
    if (object.initialPassword != null) {
      yield r'initialPassword';
      yield serializers.serialize(
        object.initialPassword,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportStaffRowDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportStaffRowDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'employeeCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.employeeCode = valueDes;
          break;
        case r'fullName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fullName = valueDes;
          break;
        case r'fullNameMr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fullNameMr = valueDes;
          break;
        case r'phone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.phone = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.role = valueDes;
          break;
        case r'wardCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.wardCode = valueDes;
          break;
        case r'officeCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.officeCode = valueDes;
          break;
        case r'reportsToCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reportsToCode = valueDes;
          break;
        case r'department':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.department = valueDes;
          break;
        case r'shiftStart':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.shiftStart = valueDes;
          break;
        case r'shiftEnd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.shiftEnd = valueDes;
          break;
        case r'initialPassword':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.initialPassword = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportStaffRowDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportStaffRowDtoBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

