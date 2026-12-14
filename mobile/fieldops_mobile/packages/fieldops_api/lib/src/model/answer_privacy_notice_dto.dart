//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'answer_privacy_notice_dto.g.dart';

/// AnswerPrivacyNoticeDto
///
/// Properties:
/// * [clientUuid] - Same value on every retry of this answer
/// * [noticeVersion] - Version of the notice that was shown
/// * [decision] 
/// * [language] - Language the notice was read in
@BuiltValue()
abstract class AnswerPrivacyNoticeDto implements Built<AnswerPrivacyNoticeDto, AnswerPrivacyNoticeDtoBuilder> {
  /// Same value on every retry of this answer
  @BuiltValueField(wireName: r'clientUuid')
  String get clientUuid;

  /// Version of the notice that was shown
  @BuiltValueField(wireName: r'noticeVersion')
  num get noticeVersion;

  @BuiltValueField(wireName: r'decision')
  AnswerPrivacyNoticeDtoDecisionEnum get decision;
  // enum decisionEnum {  ACCEPTED,  DECLINED,  WITHDRAWN,  };

  /// Language the notice was read in
  @BuiltValueField(wireName: r'language')
  AnswerPrivacyNoticeDtoLanguageEnum get language;
  // enum languageEnum {  mr,  hi,  en,  kn,  };

  AnswerPrivacyNoticeDto._();

  factory AnswerPrivacyNoticeDto([void updates(AnswerPrivacyNoticeDtoBuilder b)]) = _$AnswerPrivacyNoticeDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnswerPrivacyNoticeDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnswerPrivacyNoticeDto> get serializer => _$AnswerPrivacyNoticeDtoSerializer();
}

class _$AnswerPrivacyNoticeDtoSerializer implements PrimitiveSerializer<AnswerPrivacyNoticeDto> {
  @override
  final Iterable<Type> types = const [AnswerPrivacyNoticeDto, _$AnswerPrivacyNoticeDto];

  @override
  final String wireName = r'AnswerPrivacyNoticeDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnswerPrivacyNoticeDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientUuid';
    yield serializers.serialize(
      object.clientUuid,
      specifiedType: const FullType(String),
    );
    yield r'noticeVersion';
    yield serializers.serialize(
      object.noticeVersion,
      specifiedType: const FullType(num),
    );
    yield r'decision';
    yield serializers.serialize(
      object.decision,
      specifiedType: const FullType(AnswerPrivacyNoticeDtoDecisionEnum),
    );
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(AnswerPrivacyNoticeDtoLanguageEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AnswerPrivacyNoticeDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnswerPrivacyNoticeDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientUuid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.clientUuid = valueDes;
          break;
        case r'noticeVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.noticeVersion = valueDes;
          break;
        case r'decision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AnswerPrivacyNoticeDtoDecisionEnum),
          ) as AnswerPrivacyNoticeDtoDecisionEnum;
          result.decision = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AnswerPrivacyNoticeDtoLanguageEnum),
          ) as AnswerPrivacyNoticeDtoLanguageEnum;
          result.language = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnswerPrivacyNoticeDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnswerPrivacyNoticeDtoBuilder();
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

class AnswerPrivacyNoticeDtoDecisionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ACCEPTED')
  static const AnswerPrivacyNoticeDtoDecisionEnum ACCEPTED = _$answerPrivacyNoticeDtoDecisionEnum_ACCEPTED;
  @BuiltValueEnumConst(wireName: r'DECLINED')
  static const AnswerPrivacyNoticeDtoDecisionEnum DECLINED = _$answerPrivacyNoticeDtoDecisionEnum_DECLINED;
  @BuiltValueEnumConst(wireName: r'WITHDRAWN')
  static const AnswerPrivacyNoticeDtoDecisionEnum WITHDRAWN = _$answerPrivacyNoticeDtoDecisionEnum_WITHDRAWN;

  static Serializer<AnswerPrivacyNoticeDtoDecisionEnum> get serializer => _$answerPrivacyNoticeDtoDecisionEnumSerializer;

  const AnswerPrivacyNoticeDtoDecisionEnum._(String name): super(name);

  static BuiltSet<AnswerPrivacyNoticeDtoDecisionEnum> get values => _$answerPrivacyNoticeDtoDecisionEnumValues;
  static AnswerPrivacyNoticeDtoDecisionEnum valueOf(String name) => _$answerPrivacyNoticeDtoDecisionEnumValueOf(name);
}

class AnswerPrivacyNoticeDtoLanguageEnum extends EnumClass {

  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'mr')
  static const AnswerPrivacyNoticeDtoLanguageEnum mr = _$answerPrivacyNoticeDtoLanguageEnum_mr;
  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'hi')
  static const AnswerPrivacyNoticeDtoLanguageEnum hi = _$answerPrivacyNoticeDtoLanguageEnum_hi;
  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'en')
  static const AnswerPrivacyNoticeDtoLanguageEnum en = _$answerPrivacyNoticeDtoLanguageEnum_en;
  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'kn')
  static const AnswerPrivacyNoticeDtoLanguageEnum kn = _$answerPrivacyNoticeDtoLanguageEnum_kn;

  static Serializer<AnswerPrivacyNoticeDtoLanguageEnum> get serializer => _$answerPrivacyNoticeDtoLanguageEnumSerializer;

  const AnswerPrivacyNoticeDtoLanguageEnum._(String name): super(name);

  static BuiltSet<AnswerPrivacyNoticeDtoLanguageEnum> get values => _$answerPrivacyNoticeDtoLanguageEnumValues;
  static AnswerPrivacyNoticeDtoLanguageEnum valueOf(String name) => _$answerPrivacyNoticeDtoLanguageEnumValueOf(name);
}

