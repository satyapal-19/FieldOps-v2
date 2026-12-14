//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'consent_state_dto.g.dart';

/// ConsentStateDto
///
/// Properties:
/// * [staffId] 
/// * [status] 
/// * [needsAnswer] - No answer yet, or the notice changed since
/// * [hasConsent] - Face enrolment is allowed
/// * [currentVersion] - The notice in force
/// * [answeredVersion] 
/// * [method] 
/// * [paperRef] 
/// * [decidedAt] 
@BuiltValue()
abstract class ConsentStateDto implements Built<ConsentStateDto, ConsentStateDtoBuilder> {
  @BuiltValueField(wireName: r'staffId')
  String get staffId;

  @BuiltValueField(wireName: r'status')
  ConsentStateDtoStatusEnum get status;
  // enum statusEnum {  NONE,  ACCEPTED,  DECLINED,  WITHDRAWN,  };

  /// No answer yet, or the notice changed since
  @BuiltValueField(wireName: r'needsAnswer')
  bool get needsAnswer;

  /// Face enrolment is allowed
  @BuiltValueField(wireName: r'hasConsent')
  bool get hasConsent;

  /// The notice in force
  @BuiltValueField(wireName: r'currentVersion')
  num get currentVersion;

  @BuiltValueField(wireName: r'answeredVersion')
  num? get answeredVersion;

  @BuiltValueField(wireName: r'method')
  ConsentStateDtoMethodEnum? get method;
  // enum methodEnum {  APP,  PAPER,  };

  @BuiltValueField(wireName: r'paperRef')
  String? get paperRef;

  @BuiltValueField(wireName: r'decidedAt')
  DateTime? get decidedAt;

  ConsentStateDto._();

  factory ConsentStateDto([void updates(ConsentStateDtoBuilder b)]) = _$ConsentStateDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConsentStateDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConsentStateDto> get serializer => _$ConsentStateDtoSerializer();
}

class _$ConsentStateDtoSerializer implements PrimitiveSerializer<ConsentStateDto> {
  @override
  final Iterable<Type> types = const [ConsentStateDto, _$ConsentStateDto];

  @override
  final String wireName = r'ConsentStateDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConsentStateDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'staffId';
    yield serializers.serialize(
      object.staffId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(ConsentStateDtoStatusEnum),
    );
    yield r'needsAnswer';
    yield serializers.serialize(
      object.needsAnswer,
      specifiedType: const FullType(bool),
    );
    yield r'hasConsent';
    yield serializers.serialize(
      object.hasConsent,
      specifiedType: const FullType(bool),
    );
    yield r'currentVersion';
    yield serializers.serialize(
      object.currentVersion,
      specifiedType: const FullType(num),
    );
    yield r'answeredVersion';
    yield object.answeredVersion == null ? null : serializers.serialize(
      object.answeredVersion,
      specifiedType: const FullType.nullable(num),
    );
    yield r'method';
    yield object.method == null ? null : serializers.serialize(
      object.method,
      specifiedType: const FullType.nullable(ConsentStateDtoMethodEnum),
    );
    yield r'paperRef';
    yield object.paperRef == null ? null : serializers.serialize(
      object.paperRef,
      specifiedType: const FullType.nullable(String),
    );
    yield r'decidedAt';
    yield object.decidedAt == null ? null : serializers.serialize(
      object.decidedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConsentStateDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConsentStateDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'staffId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.staffId = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ConsentStateDtoStatusEnum),
          ) as ConsentStateDtoStatusEnum;
          result.status = valueDes;
          break;
        case r'needsAnswer':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.needsAnswer = valueDes;
          break;
        case r'hasConsent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasConsent = valueDes;
          break;
        case r'currentVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.currentVersion = valueDes;
          break;
        case r'answeredVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.answeredVersion = valueDes;
          break;
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ConsentStateDtoMethodEnum),
          ) as ConsentStateDtoMethodEnum?;
          if (valueDes == null) continue;
          result.method = valueDes;
          break;
        case r'paperRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.paperRef = valueDes;
          break;
        case r'decidedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.decidedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConsentStateDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConsentStateDtoBuilder();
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

class ConsentStateDtoStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NONE')
  static const ConsentStateDtoStatusEnum NONE = _$consentStateDtoStatusEnum_NONE;
  @BuiltValueEnumConst(wireName: r'ACCEPTED')
  static const ConsentStateDtoStatusEnum ACCEPTED = _$consentStateDtoStatusEnum_ACCEPTED;
  @BuiltValueEnumConst(wireName: r'DECLINED')
  static const ConsentStateDtoStatusEnum DECLINED = _$consentStateDtoStatusEnum_DECLINED;
  @BuiltValueEnumConst(wireName: r'WITHDRAWN')
  static const ConsentStateDtoStatusEnum WITHDRAWN = _$consentStateDtoStatusEnum_WITHDRAWN;

  static Serializer<ConsentStateDtoStatusEnum> get serializer => _$consentStateDtoStatusEnumSerializer;

  const ConsentStateDtoStatusEnum._(String name): super(name);

  static BuiltSet<ConsentStateDtoStatusEnum> get values => _$consentStateDtoStatusEnumValues;
  static ConsentStateDtoStatusEnum valueOf(String name) => _$consentStateDtoStatusEnumValueOf(name);
}

class ConsentStateDtoMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'APP')
  static const ConsentStateDtoMethodEnum APP = _$consentStateDtoMethodEnum_APP;
  @BuiltValueEnumConst(wireName: r'PAPER')
  static const ConsentStateDtoMethodEnum PAPER = _$consentStateDtoMethodEnum_PAPER;

  static Serializer<ConsentStateDtoMethodEnum> get serializer => _$consentStateDtoMethodEnumSerializer;

  const ConsentStateDtoMethodEnum._(String name): super(name);

  static BuiltSet<ConsentStateDtoMethodEnum> get values => _$consentStateDtoMethodEnumValues;
  static ConsentStateDtoMethodEnum valueOf(String name) => _$consentStateDtoMethodEnumValueOf(name);
}

