//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_notice_section_dto.g.dart';

/// PrivacyNoticeSectionDto
///
/// Properties:
/// * [key] 
/// * [heading] 
/// * [body] 
@BuiltValue()
abstract class PrivacyNoticeSectionDto implements Built<PrivacyNoticeSectionDto, PrivacyNoticeSectionDtoBuilder> {
  @BuiltValueField(wireName: r'key')
  String get key;

  @BuiltValueField(wireName: r'heading')
  String get heading;

  @BuiltValueField(wireName: r'body')
  String get body;

  PrivacyNoticeSectionDto._();

  factory PrivacyNoticeSectionDto([void updates(PrivacyNoticeSectionDtoBuilder b)]) = _$PrivacyNoticeSectionDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyNoticeSectionDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyNoticeSectionDto> get serializer => _$PrivacyNoticeSectionDtoSerializer();
}

class _$PrivacyNoticeSectionDtoSerializer implements PrimitiveSerializer<PrivacyNoticeSectionDto> {
  @override
  final Iterable<Type> types = const [PrivacyNoticeSectionDto, _$PrivacyNoticeSectionDto];

  @override
  final String wireName = r'PrivacyNoticeSectionDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyNoticeSectionDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'key';
    yield serializers.serialize(
      object.key,
      specifiedType: const FullType(String),
    );
    yield r'heading';
    yield serializers.serialize(
      object.heading,
      specifiedType: const FullType(String),
    );
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PrivacyNoticeSectionDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyNoticeSectionDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.key = valueDes;
          break;
        case r'heading':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.heading = valueDes;
          break;
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PrivacyNoticeSectionDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyNoticeSectionDtoBuilder();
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

