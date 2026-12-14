//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:fieldops_api/src/model/staff_profile_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'registered_worker_dto.g.dart';

/// RegisteredWorkerDto
///
/// Properties:
/// * [staff] 
/// * [placedToday] - Placed for today already. Otherwise the day placement follows when the inspector is placed.
@BuiltValue()
abstract class RegisteredWorkerDto implements Built<RegisteredWorkerDto, RegisteredWorkerDtoBuilder> {
  @BuiltValueField(wireName: r'staff')
  StaffProfileDto get staff;

  /// Placed for today already. Otherwise the day placement follows when the inspector is placed.
  @BuiltValueField(wireName: r'placedToday')
  bool get placedToday;

  RegisteredWorkerDto._();

  factory RegisteredWorkerDto([void updates(RegisteredWorkerDtoBuilder b)]) = _$RegisteredWorkerDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RegisteredWorkerDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RegisteredWorkerDto> get serializer => _$RegisteredWorkerDtoSerializer();
}

class _$RegisteredWorkerDtoSerializer implements PrimitiveSerializer<RegisteredWorkerDto> {
  @override
  final Iterable<Type> types = const [RegisteredWorkerDto, _$RegisteredWorkerDto];

  @override
  final String wireName = r'RegisteredWorkerDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RegisteredWorkerDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'staff';
    yield serializers.serialize(
      object.staff,
      specifiedType: const FullType(StaffProfileDto),
    );
    yield r'placedToday';
    yield serializers.serialize(
      object.placedToday,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RegisteredWorkerDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RegisteredWorkerDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'staff':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StaffProfileDto),
          ) as StaffProfileDto;
          result.staff.replace(valueDes);
          break;
        case r'placedToday':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.placedToday = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RegisteredWorkerDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RegisteredWorkerDtoBuilder();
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

