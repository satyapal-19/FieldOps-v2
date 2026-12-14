//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'register_worker_dto.g.dart';

/// RegisterWorkerDto
///
/// Properties:
/// * [employeeCode] - 2-20 letters, digits or hyphens; stored upper-case
/// * [fullName] 
/// * [fullNameMr] 
/// * [phone] - Indian mobile; the worker signs in with it
/// * [department] - Defaults to the inspector's
/// * [shiftStart] - IST HH:MM; defaults to the inspector's
/// * [shiftEnd] - IST HH:MM; defaults to the inspector's
/// * [inspectorId] - Ward inspectors: whose squad the worker joins. Inspectors leave it out.
@BuiltValue()
abstract class RegisterWorkerDto implements Built<RegisterWorkerDto, RegisterWorkerDtoBuilder> {
  /// 2-20 letters, digits or hyphens; stored upper-case
  @BuiltValueField(wireName: r'employeeCode')
  String get employeeCode;

  @BuiltValueField(wireName: r'fullName')
  String get fullName;

  @BuiltValueField(wireName: r'fullNameMr')
  String? get fullNameMr;

  /// Indian mobile; the worker signs in with it
  @BuiltValueField(wireName: r'phone')
  String get phone;

  /// Defaults to the inspector's
  @BuiltValueField(wireName: r'department')
  String? get department;

  /// IST HH:MM; defaults to the inspector's
  @BuiltValueField(wireName: r'shiftStart')
  String? get shiftStart;

  /// IST HH:MM; defaults to the inspector's
  @BuiltValueField(wireName: r'shiftEnd')
  String? get shiftEnd;

  /// Ward inspectors: whose squad the worker joins. Inspectors leave it out.
  @BuiltValueField(wireName: r'inspectorId')
  String? get inspectorId;

  RegisterWorkerDto._();

  factory RegisterWorkerDto([void updates(RegisterWorkerDtoBuilder b)]) = _$RegisterWorkerDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RegisterWorkerDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RegisterWorkerDto> get serializer => _$RegisterWorkerDtoSerializer();
}

class _$RegisterWorkerDtoSerializer implements PrimitiveSerializer<RegisterWorkerDto> {
  @override
  final Iterable<Type> types = const [RegisterWorkerDto, _$RegisterWorkerDto];

  @override
  final String wireName = r'RegisterWorkerDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RegisterWorkerDto object, {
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
    if (object.inspectorId != null) {
      yield r'inspectorId';
      yield serializers.serialize(
        object.inspectorId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RegisterWorkerDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RegisterWorkerDtoBuilder result,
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
        case r'inspectorId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.inspectorId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RegisterWorkerDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RegisterWorkerDtoBuilder();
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

