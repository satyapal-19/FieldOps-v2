// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'answer_privacy_notice_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AnswerPrivacyNoticeDtoDecisionEnum
    _$answerPrivacyNoticeDtoDecisionEnum_ACCEPTED =
    const AnswerPrivacyNoticeDtoDecisionEnum._('ACCEPTED');
const AnswerPrivacyNoticeDtoDecisionEnum
    _$answerPrivacyNoticeDtoDecisionEnum_DECLINED =
    const AnswerPrivacyNoticeDtoDecisionEnum._('DECLINED');
const AnswerPrivacyNoticeDtoDecisionEnum
    _$answerPrivacyNoticeDtoDecisionEnum_WITHDRAWN =
    const AnswerPrivacyNoticeDtoDecisionEnum._('WITHDRAWN');

AnswerPrivacyNoticeDtoDecisionEnum _$answerPrivacyNoticeDtoDecisionEnumValueOf(
    String name) {
  switch (name) {
    case 'ACCEPTED':
      return _$answerPrivacyNoticeDtoDecisionEnum_ACCEPTED;
    case 'DECLINED':
      return _$answerPrivacyNoticeDtoDecisionEnum_DECLINED;
    case 'WITHDRAWN':
      return _$answerPrivacyNoticeDtoDecisionEnum_WITHDRAWN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AnswerPrivacyNoticeDtoDecisionEnum>
    _$answerPrivacyNoticeDtoDecisionEnumValues = BuiltSet<
        AnswerPrivacyNoticeDtoDecisionEnum>(const <AnswerPrivacyNoticeDtoDecisionEnum>[
  _$answerPrivacyNoticeDtoDecisionEnum_ACCEPTED,
  _$answerPrivacyNoticeDtoDecisionEnum_DECLINED,
  _$answerPrivacyNoticeDtoDecisionEnum_WITHDRAWN,
]);

const AnswerPrivacyNoticeDtoLanguageEnum
    _$answerPrivacyNoticeDtoLanguageEnum_mr =
    const AnswerPrivacyNoticeDtoLanguageEnum._('mr');
const AnswerPrivacyNoticeDtoLanguageEnum
    _$answerPrivacyNoticeDtoLanguageEnum_hi =
    const AnswerPrivacyNoticeDtoLanguageEnum._('hi');
const AnswerPrivacyNoticeDtoLanguageEnum
    _$answerPrivacyNoticeDtoLanguageEnum_en =
    const AnswerPrivacyNoticeDtoLanguageEnum._('en');
const AnswerPrivacyNoticeDtoLanguageEnum
    _$answerPrivacyNoticeDtoLanguageEnum_kn =
    const AnswerPrivacyNoticeDtoLanguageEnum._('kn');

AnswerPrivacyNoticeDtoLanguageEnum _$answerPrivacyNoticeDtoLanguageEnumValueOf(
    String name) {
  switch (name) {
    case 'mr':
      return _$answerPrivacyNoticeDtoLanguageEnum_mr;
    case 'hi':
      return _$answerPrivacyNoticeDtoLanguageEnum_hi;
    case 'en':
      return _$answerPrivacyNoticeDtoLanguageEnum_en;
    case 'kn':
      return _$answerPrivacyNoticeDtoLanguageEnum_kn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AnswerPrivacyNoticeDtoLanguageEnum>
    _$answerPrivacyNoticeDtoLanguageEnumValues = BuiltSet<
        AnswerPrivacyNoticeDtoLanguageEnum>(const <AnswerPrivacyNoticeDtoLanguageEnum>[
  _$answerPrivacyNoticeDtoLanguageEnum_mr,
  _$answerPrivacyNoticeDtoLanguageEnum_hi,
  _$answerPrivacyNoticeDtoLanguageEnum_en,
  _$answerPrivacyNoticeDtoLanguageEnum_kn,
]);

Serializer<AnswerPrivacyNoticeDtoDecisionEnum>
    _$answerPrivacyNoticeDtoDecisionEnumSerializer =
    _$AnswerPrivacyNoticeDtoDecisionEnumSerializer();
Serializer<AnswerPrivacyNoticeDtoLanguageEnum>
    _$answerPrivacyNoticeDtoLanguageEnumSerializer =
    _$AnswerPrivacyNoticeDtoLanguageEnumSerializer();

class _$AnswerPrivacyNoticeDtoDecisionEnumSerializer
    implements PrimitiveSerializer<AnswerPrivacyNoticeDtoDecisionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACCEPTED': 'ACCEPTED',
    'DECLINED': 'DECLINED',
    'WITHDRAWN': 'WITHDRAWN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACCEPTED': 'ACCEPTED',
    'DECLINED': 'DECLINED',
    'WITHDRAWN': 'WITHDRAWN',
  };

  @override
  final Iterable<Type> types = const <Type>[AnswerPrivacyNoticeDtoDecisionEnum];
  @override
  final String wireName = 'AnswerPrivacyNoticeDtoDecisionEnum';

  @override
  Object serialize(
          Serializers serializers, AnswerPrivacyNoticeDtoDecisionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AnswerPrivacyNoticeDtoDecisionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AnswerPrivacyNoticeDtoDecisionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AnswerPrivacyNoticeDtoLanguageEnumSerializer
    implements PrimitiveSerializer<AnswerPrivacyNoticeDtoLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mr': 'mr',
    'hi': 'hi',
    'en': 'en',
    'kn': 'kn',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mr': 'mr',
    'hi': 'hi',
    'en': 'en',
    'kn': 'kn',
  };

  @override
  final Iterable<Type> types = const <Type>[AnswerPrivacyNoticeDtoLanguageEnum];
  @override
  final String wireName = 'AnswerPrivacyNoticeDtoLanguageEnum';

  @override
  Object serialize(
          Serializers serializers, AnswerPrivacyNoticeDtoLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AnswerPrivacyNoticeDtoLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AnswerPrivacyNoticeDtoLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AnswerPrivacyNoticeDto extends AnswerPrivacyNoticeDto {
  @override
  final String clientUuid;
  @override
  final num noticeVersion;
  @override
  final AnswerPrivacyNoticeDtoDecisionEnum decision;
  @override
  final AnswerPrivacyNoticeDtoLanguageEnum language;

  factory _$AnswerPrivacyNoticeDto(
          [void Function(AnswerPrivacyNoticeDtoBuilder)? updates]) =>
      (AnswerPrivacyNoticeDtoBuilder()..update(updates))._build();

  _$AnswerPrivacyNoticeDto._(
      {required this.clientUuid,
      required this.noticeVersion,
      required this.decision,
      required this.language})
      : super._();
  @override
  AnswerPrivacyNoticeDto rebuild(
          void Function(AnswerPrivacyNoticeDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AnswerPrivacyNoticeDtoBuilder toBuilder() =>
      AnswerPrivacyNoticeDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AnswerPrivacyNoticeDto &&
        clientUuid == other.clientUuid &&
        noticeVersion == other.noticeVersion &&
        decision == other.decision &&
        language == other.language;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientUuid.hashCode);
    _$hash = $jc(_$hash, noticeVersion.hashCode);
    _$hash = $jc(_$hash, decision.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AnswerPrivacyNoticeDto')
          ..add('clientUuid', clientUuid)
          ..add('noticeVersion', noticeVersion)
          ..add('decision', decision)
          ..add('language', language))
        .toString();
  }
}

class AnswerPrivacyNoticeDtoBuilder
    implements Builder<AnswerPrivacyNoticeDto, AnswerPrivacyNoticeDtoBuilder> {
  _$AnswerPrivacyNoticeDto? _$v;

  String? _clientUuid;
  String? get clientUuid => _$this._clientUuid;
  set clientUuid(String? clientUuid) => _$this._clientUuid = clientUuid;

  num? _noticeVersion;
  num? get noticeVersion => _$this._noticeVersion;
  set noticeVersion(num? noticeVersion) =>
      _$this._noticeVersion = noticeVersion;

  AnswerPrivacyNoticeDtoDecisionEnum? _decision;
  AnswerPrivacyNoticeDtoDecisionEnum? get decision => _$this._decision;
  set decision(AnswerPrivacyNoticeDtoDecisionEnum? decision) =>
      _$this._decision = decision;

  AnswerPrivacyNoticeDtoLanguageEnum? _language;
  AnswerPrivacyNoticeDtoLanguageEnum? get language => _$this._language;
  set language(AnswerPrivacyNoticeDtoLanguageEnum? language) =>
      _$this._language = language;

  AnswerPrivacyNoticeDtoBuilder() {
    AnswerPrivacyNoticeDto._defaults(this);
  }

  AnswerPrivacyNoticeDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientUuid = $v.clientUuid;
      _noticeVersion = $v.noticeVersion;
      _decision = $v.decision;
      _language = $v.language;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AnswerPrivacyNoticeDto other) {
    _$v = other as _$AnswerPrivacyNoticeDto;
  }

  @override
  void update(void Function(AnswerPrivacyNoticeDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AnswerPrivacyNoticeDto build() => _build();

  _$AnswerPrivacyNoticeDto _build() {
    final _$result = _$v ??
        _$AnswerPrivacyNoticeDto._(
          clientUuid: BuiltValueNullFieldError.checkNotNull(
              clientUuid, r'AnswerPrivacyNoticeDto', 'clientUuid'),
          noticeVersion: BuiltValueNullFieldError.checkNotNull(
              noticeVersion, r'AnswerPrivacyNoticeDto', 'noticeVersion'),
          decision: BuiltValueNullFieldError.checkNotNull(
              decision, r'AnswerPrivacyNoticeDto', 'decision'),
          language: BuiltValueNullFieldError.checkNotNull(
              language, r'AnswerPrivacyNoticeDto', 'language'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
