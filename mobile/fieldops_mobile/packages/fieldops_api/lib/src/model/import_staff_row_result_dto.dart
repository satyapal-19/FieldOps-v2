//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_staff_row_result_dto.g.dart';

/// ImportStaffRowResultDto
///
/// Properties:
/// * [row] - 1-based data row in the request (header not counted)
/// * [employeeCode] 
/// * [status] - EXISTS: that employee code is already on file (left unchanged)
/// * [code] - Error code when FAILED
/// * [reason] - Why the row failed (English)
/// * [staffId] 
@BuiltValue()
abstract class ImportStaffRowResultDto implements Built<ImportStaffRowResultDto, ImportStaffRowResultDtoBuilder> {
  /// 1-based data row in the request (header not counted)
  @BuiltValueField(wireName: r'row')
  num get row;

  @BuiltValueField(wireName: r'employeeCode')
  String get employeeCode;

  /// EXISTS: that employee code is already on file (left unchanged)
  @BuiltValueField(wireName: r'status')
  ImportStaffRowResultDtoStatusEnum get status;
  // enum statusEnum {  CREATED,  EXISTS,  FAILED,  };

  /// Error code when FAILED
  @BuiltValueField(wireName: r'code')
  String? get code;

  /// Why the row failed (English)
  @BuiltValueField(wireName: r'reason')
  String? get reason;

  @BuiltValueField(wireName: r'staffId')
  String? get staffId;

  ImportStaffRowResultDto._();

  factory ImportStaffRowResultDto([void updates(ImportStaffRowResultDtoBuilder b)]) = _$ImportStaffRowResultDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportStaffRowResultDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportStaffRowResultDto> get serializer => _$ImportStaffRowResultDtoSerializer();
}

class _$ImportStaffRowResultDtoSerializer implements PrimitiveSerializer<ImportStaffRowResultDto> {
  @override
  final Iterable<Type> types = const [ImportStaffRowResultDto, _$ImportStaffRowResultDto];

  @override
  final String wireName = r'ImportStaffRowResultDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportStaffRowResultDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'row';
    yield serializers.serialize(
      object.row,
      specifiedType: const FullType(num),
    );
    yield r'employeeCode';
    yield serializers.serialize(
      object.employeeCode,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(ImportStaffRowResultDtoStatusEnum),
    );
    if (object.code != null) {
      yield r'code';
      yield serializers.serialize(
        object.code,
        specifiedType: const FullType(String),
      );
    }
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType(String),
      );
    }
    if (object.staffId != null) {
      yield r'staffId';
      yield serializers.serialize(
        object.staffId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportStaffRowResultDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportStaffRowResultDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'row':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.row = valueDes;
          break;
        case r'employeeCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.employeeCode = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ImportStaffRowResultDtoStatusEnum),
          ) as ImportStaffRowResultDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        case r'staffId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.staffId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportStaffRowResultDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportStaffRowResultDtoBuilder();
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

class ImportStaffRowResultDtoStatusEnum extends EnumClass {

  /// EXISTS: that employee code is already on file (left unchanged)
  @BuiltValueEnumConst(wireName: r'CREATED')
  static const ImportStaffRowResultDtoStatusEnum CREATED = _$importStaffRowResultDtoStatusEnum_CREATED;
  /// EXISTS: that employee code is already on file (left unchanged)
  @BuiltValueEnumConst(wireName: r'EXISTS')
  static const ImportStaffRowResultDtoStatusEnum EXISTS = _$importStaffRowResultDtoStatusEnum_EXISTS;
  /// EXISTS: that employee code is already on file (left unchanged)
  @BuiltValueEnumConst(wireName: r'FAILED')
  static const ImportStaffRowResultDtoStatusEnum FAILED = _$importStaffRowResultDtoStatusEnum_FAILED;

  static Serializer<ImportStaffRowResultDtoStatusEnum> get serializer => _$importStaffRowResultDtoStatusEnumSerializer;

  const ImportStaffRowResultDtoStatusEnum._(String name): super(name);

  static BuiltSet<ImportStaffRowResultDtoStatusEnum> get values => _$importStaffRowResultDtoStatusEnumValues;
  static ImportStaffRowResultDtoStatusEnum valueOf(String name) => _$importStaffRowResultDtoStatusEnumValueOf(name);
}

