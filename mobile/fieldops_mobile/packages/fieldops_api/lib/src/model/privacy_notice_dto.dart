//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:fieldops_api/src/model/privacy_notice_text_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_notice_dto.g.dart';

/// PrivacyNoticeDto
///
/// Properties:
/// * [version] 
/// * [publishedOn] 
/// * [contactName] - Who answers privacy questions; null until SMKMC names someone
/// * [contactPhone] 
/// * [contactEmail] 
/// * [texts] 
@BuiltValue()
abstract class PrivacyNoticeDto implements Built<PrivacyNoticeDto, PrivacyNoticeDtoBuilder> {
  @BuiltValueField(wireName: r'version')
  num get version;

  @BuiltValueField(wireName: r'publishedOn')
  String get publishedOn;

  /// Who answers privacy questions; null until SMKMC names someone
  @BuiltValueField(wireName: r'contactName')
  String? get contactName;

  @BuiltValueField(wireName: r'contactPhone')
  String? get contactPhone;

  @BuiltValueField(wireName: r'contactEmail')
  String? get contactEmail;

  @BuiltValueField(wireName: r'texts')
  BuiltList<PrivacyNoticeTextDto> get texts;

  PrivacyNoticeDto._();

  factory PrivacyNoticeDto([void updates(PrivacyNoticeDtoBuilder b)]) = _$PrivacyNoticeDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyNoticeDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyNoticeDto> get serializer => _$PrivacyNoticeDtoSerializer();
}

class _$PrivacyNoticeDtoSerializer implements PrimitiveSerializer<PrivacyNoticeDto> {
  @override
  final Iterable<Type> types = const [PrivacyNoticeDto, _$PrivacyNoticeDto];

  @override
  final String wireName = r'PrivacyNoticeDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyNoticeDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(num),
    );
    yield r'publishedOn';
    yield serializers.serialize(
      object.publishedOn,
      specifiedType: const FullType(String),
    );
    yield r'contactName';
    yield object.contactName == null ? null : serializers.serialize(
      object.contactName,
      specifiedType: const FullType.nullable(String),
    );
    yield r'contactPhone';
    yield object.contactPhone == null ? null : serializers.serialize(
      object.contactPhone,
      specifiedType: const FullType.nullable(String),
    );
    yield r'contactEmail';
    yield object.contactEmail == null ? null : serializers.serialize(
      object.contactEmail,
      specifiedType: const FullType.nullable(String),
    );
    yield r'texts';
    yield serializers.serialize(
      object.texts,
      specifiedType: const FullType(BuiltList, [FullType(PrivacyNoticeTextDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PrivacyNoticeDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyNoticeDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.version = valueDes;
          break;
        case r'publishedOn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.publishedOn = valueDes;
          break;
        case r'contactName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.contactName = valueDes;
          break;
        case r'contactPhone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.contactPhone = valueDes;
          break;
        case r'contactEmail':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.contactEmail = valueDes;
          break;
        case r'texts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PrivacyNoticeTextDto)]),
          ) as BuiltList<PrivacyNoticeTextDto>;
          result.texts.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PrivacyNoticeDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyNoticeDtoBuilder();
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

