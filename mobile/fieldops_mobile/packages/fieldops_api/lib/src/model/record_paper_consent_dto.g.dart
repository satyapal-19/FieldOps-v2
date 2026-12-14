// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'record_paper_consent_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecordPaperConsentDtoDecisionEnum
    _$recordPaperConsentDtoDecisionEnum_ACCEPTED =
    const RecordPaperConsentDtoDecisionEnum._('ACCEPTED');
const RecordPaperConsentDtoDecisionEnum
    _$recordPaperConsentDtoDecisionEnum_DECLINED =
    const RecordPaperConsentDtoDecisionEnum._('DECLINED');
const RecordPaperConsentDtoDecisionEnum
    _$recordPaperConsentDtoDecisionEnum_WITHDRAWN =
    const RecordPaperConsentDtoDecisionEnum._('WITHDRAWN');

RecordPaperConsentDtoDecisionEnum _$recordPaperConsentDtoDecisionEnumValueOf(
    String name) {
  switch (name) {
    case 'ACCEPTED':
      return _$recordPaperConsentDtoDecisionEnum_ACCEPTED;
    case 'DECLINED':
      return _$recordPaperConsentDtoDecisionEnum_DECLINED;
    case 'WITHDRAWN':
      return _$recordPaperConsentDtoDecisionEnum_WITHDRAWN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecordPaperConsentDtoDecisionEnum>
    _$recordPaperConsentDtoDecisionEnumValues = BuiltSet<
        RecordPaperConsentDtoDecisionEnum>(const <RecordPaperConsentDtoDecisionEnum>[
  _$recordPaperConsentDtoDecisionEnum_ACCEPTED,
  _$recordPaperConsentDtoDecisionEnum_DECLINED,
  _$recordPaperConsentDtoDecisionEnum_WITHDRAWN,
]);

const RecordPaperConsentDtoLanguageEnum _$recordPaperConsentDtoLanguageEnum_mr =
    const RecordPaperConsentDtoLanguageEnum._('mr');
const RecordPaperConsentDtoLanguageEnum _$recordPaperConsentDtoLanguageEnum_hi =
    const RecordPaperConsentDtoLanguageEnum._('hi');
const RecordPaperConsentDtoLanguageEnum _$recordPaperConsentDtoLanguageEnum_en =
    const RecordPaperConsentDtoLanguageEnum._('en');
const RecordPaperConsentDtoLanguageEnum _$recordPaperConsentDtoLanguageEnum_kn =
    const RecordPaperConsentDtoLanguageEnum._('kn');

RecordPaperConsentDtoLanguageEnum _$recordPaperConsentDtoLanguageEnumValueOf(
    String name) {
  switch (name) {
    case 'mr':
      return _$recordPaperConsentDtoLanguageEnum_mr;
    case 'hi':
      return _$recordPaperConsentDtoLanguageEnum_hi;
    case 'en':
      return _$recordPaperConsentDtoLanguageEnum_en;
    case 'kn':
      return _$recordPaperConsentDtoLanguageEnum_kn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecordPaperConsentDtoLanguageEnum>
    _$recordPaperConsentDtoLanguageEnumValues = BuiltSet<
        RecordPaperConsentDtoLanguageEnum>(const <RecordPaperConsentDtoLanguageEnum>[
  _$recordPaperConsentDtoLanguageEnum_mr,
  _$recordPaperConsentDtoLanguageEnum_hi,
  _$recordPaperConsentDtoLanguageEnum_en,
  _$recordPaperConsentDtoLanguageEnum_kn,
]);

Serializer<RecordPaperConsentDtoDecisionEnum>
    _$recordPaperConsentDtoDecisionEnumSerializer =
    _$RecordPaperConsentDtoDecisionEnumSerializer();
Serializer<RecordPaperConsentDtoLanguageEnum>
    _$recordPaperConsentDtoLanguageEnumSerializer =
    _$RecordPaperConsentDtoLanguageEnumSerializer();

class _$RecordPaperConsentDtoDecisionEnumSerializer
    implements PrimitiveSerializer<RecordPaperConsentDtoDecisionEnum> {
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
  final Iterable<Type> types = const <Type>[RecordPaperConsentDtoDecisionEnum];
  @override
  final String wireName = 'RecordPaperConsentDtoDecisionEnum';

  @override
  Object serialize(
          Serializers serializers, RecordPaperConsentDtoDecisionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecordPaperConsentDtoDecisionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecordPaperConsentDtoDecisionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RecordPaperConsentDtoLanguageEnumSerializer
    implements PrimitiveSerializer<RecordPaperConsentDtoLanguageEnum> {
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
  final Iterable<Type> types = const <Type>[RecordPaperConsentDtoLanguageEnum];
  @override
  final String wireName = 'RecordPaperConsentDtoLanguageEnum';

  @override
  Object serialize(
          Serializers serializers, RecordPaperConsentDtoLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecordPaperConsentDtoLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecordPaperConsentDtoLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RecordPaperConsentDto extends RecordPaperConsentDto {
  @override
  final String clientUuid;
  @override
  final num noticeVersion;
  @override
  final RecordPaperConsentDtoDecisionEnum decision;
  @override
  final RecordPaperConsentDtoLanguageEnum language;
  @override
  final String paperRef;

  factory _$RecordPaperConsentDto(
          [void Function(RecordPaperConsentDtoBuilder)? updates]) =>
      (RecordPaperConsentDtoBuilder()..update(updates))._build();

  _$RecordPaperConsentDto._(
      {required this.clientUuid,
      required this.noticeVersion,
      required this.decision,
      required this.language,
      required this.paperRef})
      : super._();
  @override
  RecordPaperConsentDto rebuild(
          void Function(RecordPaperConsentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecordPaperConsentDtoBuilder toBuilder() =>
      RecordPaperConsentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecordPaperConsentDto &&
        clientUuid == other.clientUuid &&
        noticeVersion == other.noticeVersion &&
        decision == other.decision &&
        language == other.language &&
        paperRef == other.paperRef;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientUuid.hashCode);
    _$hash = $jc(_$hash, noticeVersion.hashCode);
    _$hash = $jc(_$hash, decision.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, paperRef.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecordPaperConsentDto')
          ..add('clientUuid', clientUuid)
          ..add('noticeVersion', noticeVersion)
          ..add('decision', decision)
          ..add('language', language)
          ..add('paperRef', paperRef))
        .toString();
  }
}

class RecordPaperConsentDtoBuilder
    implements Builder<RecordPaperConsentDto, RecordPaperConsentDtoBuilder> {
  _$RecordPaperConsentDto? _$v;

  String? _clientUuid;
  String? get clientUuid => _$this._clientUuid;
  set clientUuid(String? clientUuid) => _$this._clientUuid = clientUuid;

  num? _noticeVersion;
  num? get noticeVersion => _$this._noticeVersion;
  set noticeVersion(num? noticeVersion) =>
      _$this._noticeVersion = noticeVersion;

  RecordPaperConsentDtoDecisionEnum? _decision;
  RecordPaperConsentDtoDecisionEnum? get decision => _$this._decision;
  set decision(RecordPaperConsentDtoDecisionEnum? decision) =>
      _$this._decision = decision;

  RecordPaperConsentDtoLanguageEnum? _language;
  RecordPaperConsentDtoLanguageEnum? get language => _$this._language;
  set language(RecordPaperConsentDtoLanguageEnum? language) =>
      _$this._language = language;

  String? _paperRef;
  String? get paperRef => _$this._paperRef;
  set paperRef(String? paperRef) => _$this._paperRef = paperRef;

  RecordPaperConsentDtoBuilder() {
    RecordPaperConsentDto._defaults(this);
  }

  RecordPaperConsentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientUuid = $v.clientUuid;
      _noticeVersion = $v.noticeVersion;
      _decision = $v.decision;
      _language = $v.language;
      _paperRef = $v.paperRef;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecordPaperConsentDto other) {
    _$v = other as _$RecordPaperConsentDto;
  }

  @override
  void update(void Function(RecordPaperConsentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecordPaperConsentDto build() => _build();

  _$RecordPaperConsentDto _build() {
    final _$result = _$v ??
        _$RecordPaperConsentDto._(
          clientUuid: BuiltValueNullFieldError.checkNotNull(
              clientUuid, r'RecordPaperConsentDto', 'clientUuid'),
          noticeVersion: BuiltValueNullFieldError.checkNotNull(
              noticeVersion, r'RecordPaperConsentDto', 'noticeVersion'),
          decision: BuiltValueNullFieldError.checkNotNull(
              decision, r'RecordPaperConsentDto', 'decision'),
          language: BuiltValueNullFieldError.checkNotNull(
              language, r'RecordPaperConsentDto', 'language'),
          paperRef: BuiltValueNullFieldError.checkNotNull(
              paperRef, r'RecordPaperConsentDto', 'paperRef'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
