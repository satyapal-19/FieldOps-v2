//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'record_paper_consent_dto.g.dart';

/// RecordPaperConsentDto
///
/// Properties:
/// * [clientUuid] - Same value on every retry of this answer
/// * [noticeVersion] - Version of the notice that was shown
/// * [decision] 
/// * [language] - Language the notice was read in
/// * [paperRef] - Where the signed form is filed
@BuiltValue()
abstract class RecordPaperConsentDto implements Built<RecordPaperConsentDto, RecordPaperConsentDtoBuilder> {
  /// Same value on every retry of this answer
  @BuiltValueField(wireName: r'clientUuid')
  String get clientUuid;

  /// Version of the notice that was shown
  @BuiltValueField(wireName: r'noticeVersion')
  num get noticeVersion;

  @BuiltValueField(wireName: r'decision')
  RecordPaperConsentDtoDecisionEnum get decision;
  // enum decisionEnum {  ACCEPTED,  DECLINED,  WITHDRAWN,  };

  /// Language the notice was read in
  @BuiltValueField(wireName: r'language')
  RecordPaperConsentDtoLanguageEnum get language;
  // enum languageEnum {  mr,  hi,  en,  kn,  };

  /// Where the signed form is filed
  @BuiltValueField(wireName: r'paperRef')
  String get paperRef;

  RecordPaperConsentDto._();

  factory RecordPaperConsentDto([void updates(RecordPaperConsentDtoBuilder b)]) = _$RecordPaperConsentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecordPaperConsentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecordPaperConsentDto> get serializer => _$RecordPaperConsentDtoSerializer();
}

class _$RecordPaperConsentDtoSerializer implements PrimitiveSerializer<RecordPaperConsentDto> {
  @override
  final Iterable<Type> types = const [RecordPaperConsentDto, _$RecordPaperConsentDto];

  @override
  final String wireName = r'RecordPaperConsentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecordPaperConsentDto object, {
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
      specifiedType: const FullType(RecordPaperConsentDtoDecisionEnum),
    );
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(RecordPaperConsentDtoLanguageEnum),
    );
    yield r'paperRef';
    yield serializers.serialize(
      object.paperRef,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecordPaperConsentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecordPaperConsentDtoBuilder result,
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
            specifiedType: const FullType(RecordPaperConsentDtoDecisionEnum),
          ) as RecordPaperConsentDtoDecisionEnum;
          result.decision = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecordPaperConsentDtoLanguageEnum),
          ) as RecordPaperConsentDtoLanguageEnum;
          result.language = valueDes;
          break;
        case r'paperRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.paperRef = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecordPaperConsentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecordPaperConsentDtoBuilder();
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

class RecordPaperConsentDtoDecisionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ACCEPTED')
  static const RecordPaperConsentDtoDecisionEnum ACCEPTED = _$recordPaperConsentDtoDecisionEnum_ACCEPTED;
  @BuiltValueEnumConst(wireName: r'DECLINED')
  static const RecordPaperConsentDtoDecisionEnum DECLINED = _$recordPaperConsentDtoDecisionEnum_DECLINED;
  @BuiltValueEnumConst(wireName: r'WITHDRAWN')
  static const RecordPaperConsentDtoDecisionEnum WITHDRAWN = _$recordPaperConsentDtoDecisionEnum_WITHDRAWN;

  static Serializer<RecordPaperConsentDtoDecisionEnum> get serializer => _$recordPaperConsentDtoDecisionEnumSerializer;

  const RecordPaperConsentDtoDecisionEnum._(String name): super(name);

  static BuiltSet<RecordPaperConsentDtoDecisionEnum> get values => _$recordPaperConsentDtoDecisionEnumValues;
  static RecordPaperConsentDtoDecisionEnum valueOf(String name) => _$recordPaperConsentDtoDecisionEnumValueOf(name);
}

class RecordPaperConsentDtoLanguageEnum extends EnumClass {

  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'mr')
  static const RecordPaperConsentDtoLanguageEnum mr = _$recordPaperConsentDtoLanguageEnum_mr;
  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'hi')
  static const RecordPaperConsentDtoLanguageEnum hi = _$recordPaperConsentDtoLanguageEnum_hi;
  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'en')
  static const RecordPaperConsentDtoLanguageEnum en = _$recordPaperConsentDtoLanguageEnum_en;
  /// Language the notice was read in
  @BuiltValueEnumConst(wireName: r'kn')
  static const RecordPaperConsentDtoLanguageEnum kn = _$recordPaperConsentDtoLanguageEnum_kn;

  static Serializer<RecordPaperConsentDtoLanguageEnum> get serializer => _$recordPaperConsentDtoLanguageEnumSerializer;

  const RecordPaperConsentDtoLanguageEnum._(String name): super(name);

  static BuiltSet<RecordPaperConsentDtoLanguageEnum> get values => _$recordPaperConsentDtoLanguageEnumValues;
  static RecordPaperConsentDtoLanguageEnum valueOf(String name) => _$recordPaperConsentDtoLanguageEnumValueOf(name);
}

