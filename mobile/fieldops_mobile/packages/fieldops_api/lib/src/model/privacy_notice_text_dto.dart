//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:fieldops_api/src/model/privacy_notice_section_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_notice_text_dto.g.dart';

/// PrivacyNoticeTextDto
///
/// Properties:
/// * [language] 
/// * [title] 
/// * [sections] 
/// * [consent] - The sentence the person agrees to
@BuiltValue()
abstract class PrivacyNoticeTextDto implements Built<PrivacyNoticeTextDto, PrivacyNoticeTextDtoBuilder> {
  @BuiltValueField(wireName: r'language')
  PrivacyNoticeTextDtoLanguageEnum get language;
  // enum languageEnum {  mr,  hi,  en,  kn,  };

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'sections')
  BuiltList<PrivacyNoticeSectionDto> get sections;

  /// The sentence the person agrees to
  @BuiltValueField(wireName: r'consent')
  String get consent;

  PrivacyNoticeTextDto._();

  factory PrivacyNoticeTextDto([void updates(PrivacyNoticeTextDtoBuilder b)]) = _$PrivacyNoticeTextDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyNoticeTextDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyNoticeTextDto> get serializer => _$PrivacyNoticeTextDtoSerializer();
}

class _$PrivacyNoticeTextDtoSerializer implements PrimitiveSerializer<PrivacyNoticeTextDto> {
  @override
  final Iterable<Type> types = const [PrivacyNoticeTextDto, _$PrivacyNoticeTextDto];

  @override
  final String wireName = r'PrivacyNoticeTextDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyNoticeTextDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(PrivacyNoticeTextDtoLanguageEnum),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'sections';
    yield serializers.serialize(
      object.sections,
      specifiedType: const FullType(BuiltList, [FullType(PrivacyNoticeSectionDto)]),
    );
    yield r'consent';
    yield serializers.serialize(
      object.consent,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PrivacyNoticeTextDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrivacyNoticeTextDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PrivacyNoticeTextDtoLanguageEnum),
          ) as PrivacyNoticeTextDtoLanguageEnum;
          result.language = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'sections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PrivacyNoticeSectionDto)]),
          ) as BuiltList<PrivacyNoticeSectionDto>;
          result.sections.replace(valueDes);
          break;
        case r'consent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.consent = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PrivacyNoticeTextDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyNoticeTextDtoBuilder();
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

class PrivacyNoticeTextDtoLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mr')
  static const PrivacyNoticeTextDtoLanguageEnum mr = _$privacyNoticeTextDtoLanguageEnum_mr;
  @BuiltValueEnumConst(wireName: r'hi')
  static const PrivacyNoticeTextDtoLanguageEnum hi = _$privacyNoticeTextDtoLanguageEnum_hi;
  @BuiltValueEnumConst(wireName: r'en')
  static const PrivacyNoticeTextDtoLanguageEnum en = _$privacyNoticeTextDtoLanguageEnum_en;
  @BuiltValueEnumConst(wireName: r'kn')
  static const PrivacyNoticeTextDtoLanguageEnum kn = _$privacyNoticeTextDtoLanguageEnum_kn;

  static Serializer<PrivacyNoticeTextDtoLanguageEnum> get serializer => _$privacyNoticeTextDtoLanguageEnumSerializer;

  const PrivacyNoticeTextDtoLanguageEnum._(String name): super(name);

  static BuiltSet<PrivacyNoticeTextDtoLanguageEnum> get values => _$privacyNoticeTextDtoLanguageEnumValues;
  static PrivacyNoticeTextDtoLanguageEnum valueOf(String name) => _$privacyNoticeTextDtoLanguageEnumValueOf(name);
}

