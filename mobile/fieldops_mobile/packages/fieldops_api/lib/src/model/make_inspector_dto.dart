//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'make_inspector_dto.g.dart';

/// MakeInspectorDto
///
/// Properties:
/// * [expectedVersion] - The version you last read; stale versions get 409
@BuiltValue()
abstract class MakeInspectorDto implements Built<MakeInspectorDto, MakeInspectorDtoBuilder> {
  /// The version you last read; stale versions get 409
  @BuiltValueField(wireName: r'expectedVersion')
  num get expectedVersion;

  MakeInspectorDto._();

  factory MakeInspectorDto([void updates(MakeInspectorDtoBuilder b)]) = _$MakeInspectorDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MakeInspectorDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MakeInspectorDto> get serializer => _$MakeInspectorDtoSerializer();
}

class _$MakeInspectorDtoSerializer implements PrimitiveSerializer<MakeInspectorDto> {
  @override
  final Iterable<Type> types = const [MakeInspectorDto, _$MakeInspectorDto];

  @override
  final String wireName = r'MakeInspectorDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MakeInspectorDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expectedVersion';
    yield serializers.serialize(
      object.expectedVersion,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MakeInspectorDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MakeInspectorDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expectedVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.expectedVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MakeInspectorDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MakeInspectorDtoBuilder();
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

