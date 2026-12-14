// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_state_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ConsentStateDtoStatusEnum _$consentStateDtoStatusEnum_NONE =
    const ConsentStateDtoStatusEnum._('NONE');
const ConsentStateDtoStatusEnum _$consentStateDtoStatusEnum_ACCEPTED =
    const ConsentStateDtoStatusEnum._('ACCEPTED');
const ConsentStateDtoStatusEnum _$consentStateDtoStatusEnum_DECLINED =
    const ConsentStateDtoStatusEnum._('DECLINED');
const ConsentStateDtoStatusEnum _$consentStateDtoStatusEnum_WITHDRAWN =
    const ConsentStateDtoStatusEnum._('WITHDRAWN');

ConsentStateDtoStatusEnum _$consentStateDtoStatusEnumValueOf(String name) {
  switch (name) {
    case 'NONE':
      return _$consentStateDtoStatusEnum_NONE;
    case 'ACCEPTED':
      return _$consentStateDtoStatusEnum_ACCEPTED;
    case 'DECLINED':
      return _$consentStateDtoStatusEnum_DECLINED;
    case 'WITHDRAWN':
      return _$consentStateDtoStatusEnum_WITHDRAWN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ConsentStateDtoStatusEnum> _$consentStateDtoStatusEnumValues =
    BuiltSet<ConsentStateDtoStatusEnum>(const <ConsentStateDtoStatusEnum>[
  _$consentStateDtoStatusEnum_NONE,
  _$consentStateDtoStatusEnum_ACCEPTED,
  _$consentStateDtoStatusEnum_DECLINED,
  _$consentStateDtoStatusEnum_WITHDRAWN,
]);

const ConsentStateDtoMethodEnum _$consentStateDtoMethodEnum_APP =
    const ConsentStateDtoMethodEnum._('APP');
const ConsentStateDtoMethodEnum _$consentStateDtoMethodEnum_PAPER =
    const ConsentStateDtoMethodEnum._('PAPER');

ConsentStateDtoMethodEnum _$consentStateDtoMethodEnumValueOf(String name) {
  switch (name) {
    case 'APP':
      return _$consentStateDtoMethodEnum_APP;
    case 'PAPER':
      return _$consentStateDtoMethodEnum_PAPER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ConsentStateDtoMethodEnum> _$consentStateDtoMethodEnumValues =
    BuiltSet<ConsentStateDtoMethodEnum>(const <ConsentStateDtoMethodEnum>[
  _$consentStateDtoMethodEnum_APP,
  _$consentStateDtoMethodEnum_PAPER,
]);

Serializer<ConsentStateDtoStatusEnum> _$consentStateDtoStatusEnumSerializer =
    _$ConsentStateDtoStatusEnumSerializer();
Serializer<ConsentStateDtoMethodEnum> _$consentStateDtoMethodEnumSerializer =
    _$ConsentStateDtoMethodEnumSerializer();

class _$ConsentStateDtoStatusEnumSerializer
    implements PrimitiveSerializer<ConsentStateDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NONE': 'NONE',
    'ACCEPTED': 'ACCEPTED',
    'DECLINED': 'DECLINED',
    'WITHDRAWN': 'WITHDRAWN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NONE': 'NONE',
    'ACCEPTED': 'ACCEPTED',
    'DECLINED': 'DECLINED',
    'WITHDRAWN': 'WITHDRAWN',
  };

  @override
  final Iterable<Type> types = const <Type>[ConsentStateDtoStatusEnum];
  @override
  final String wireName = 'ConsentStateDtoStatusEnum';

  @override
  Object serialize(Serializers serializers, ConsentStateDtoStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ConsentStateDtoStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ConsentStateDtoStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ConsentStateDtoMethodEnumSerializer
    implements PrimitiveSerializer<ConsentStateDtoMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'APP': 'APP',
    'PAPER': 'PAPER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'APP': 'APP',
    'PAPER': 'PAPER',
  };

  @override
  final Iterable<Type> types = const <Type>[ConsentStateDtoMethodEnum];
  @override
  final String wireName = 'ConsentStateDtoMethodEnum';

  @override
  Object serialize(Serializers serializers, ConsentStateDtoMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ConsentStateDtoMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ConsentStateDtoMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ConsentStateDto extends ConsentStateDto {
  @override
  final String staffId;
  @override
  final ConsentStateDtoStatusEnum status;
  @override
  final bool needsAnswer;
  @override
  final bool hasConsent;
  @override
  final num currentVersion;
  @override
  final num? answeredVersion;
  @override
  final ConsentStateDtoMethodEnum? method;
  @override
  final String? paperRef;
  @override
  final DateTime? decidedAt;

  factory _$ConsentStateDto([void Function(ConsentStateDtoBuilder)? updates]) =>
      (ConsentStateDtoBuilder()..update(updates))._build();

  _$ConsentStateDto._(
      {required this.staffId,
      required this.status,
      required this.needsAnswer,
      required this.hasConsent,
      required this.currentVersion,
      this.answeredVersion,
      this.method,
      this.paperRef,
      this.decidedAt})
      : super._();
  @override
  ConsentStateDto rebuild(void Function(ConsentStateDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConsentStateDtoBuilder toBuilder() => ConsentStateDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConsentStateDto &&
        staffId == other.staffId &&
        status == other.status &&
        needsAnswer == other.needsAnswer &&
        hasConsent == other.hasConsent &&
        currentVersion == other.currentVersion &&
        answeredVersion == other.answeredVersion &&
        method == other.method &&
        paperRef == other.paperRef &&
        decidedAt == other.decidedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, staffId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, needsAnswer.hashCode);
    _$hash = $jc(_$hash, hasConsent.hashCode);
    _$hash = $jc(_$hash, currentVersion.hashCode);
    _$hash = $jc(_$hash, answeredVersion.hashCode);
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, paperRef.hashCode);
    _$hash = $jc(_$hash, decidedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConsentStateDto')
          ..add('staffId', staffId)
          ..add('status', status)
          ..add('needsAnswer', needsAnswer)
          ..add('hasConsent', hasConsent)
          ..add('currentVersion', currentVersion)
          ..add('answeredVersion', answeredVersion)
          ..add('method', method)
          ..add('paperRef', paperRef)
          ..add('decidedAt', decidedAt))
        .toString();
  }
}

class ConsentStateDtoBuilder
    implements Builder<ConsentStateDto, ConsentStateDtoBuilder> {
  _$ConsentStateDto? _$v;

  String? _staffId;
  String? get staffId => _$this._staffId;
  set staffId(String? staffId) => _$this._staffId = staffId;

  ConsentStateDtoStatusEnum? _status;
  ConsentStateDtoStatusEnum? get status => _$this._status;
  set status(ConsentStateDtoStatusEnum? status) => _$this._status = status;

  bool? _needsAnswer;
  bool? get needsAnswer => _$this._needsAnswer;
  set needsAnswer(bool? needsAnswer) => _$this._needsAnswer = needsAnswer;

  bool? _hasConsent;
  bool? get hasConsent => _$this._hasConsent;
  set hasConsent(bool? hasConsent) => _$this._hasConsent = hasConsent;

  num? _currentVersion;
  num? get currentVersion => _$this._currentVersion;
  set currentVersion(num? currentVersion) =>
      _$this._currentVersion = currentVersion;

  num? _answeredVersion;
  num? get answeredVersion => _$this._answeredVersion;
  set answeredVersion(num? answeredVersion) =>
      _$this._answeredVersion = answeredVersion;

  ConsentStateDtoMethodEnum? _method;
  ConsentStateDtoMethodEnum? get method => _$this._method;
  set method(ConsentStateDtoMethodEnum? method) => _$this._method = method;

  String? _paperRef;
  String? get paperRef => _$this._paperRef;
  set paperRef(String? paperRef) => _$this._paperRef = paperRef;

  DateTime? _decidedAt;
  DateTime? get decidedAt => _$this._decidedAt;
  set decidedAt(DateTime? decidedAt) => _$this._decidedAt = decidedAt;

  ConsentStateDtoBuilder() {
    ConsentStateDto._defaults(this);
  }

  ConsentStateDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _staffId = $v.staffId;
      _status = $v.status;
      _needsAnswer = $v.needsAnswer;
      _hasConsent = $v.hasConsent;
      _currentVersion = $v.currentVersion;
      _answeredVersion = $v.answeredVersion;
      _method = $v.method;
      _paperRef = $v.paperRef;
      _decidedAt = $v.decidedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConsentStateDto other) {
    _$v = other as _$ConsentStateDto;
  }

  @override
  void update(void Function(ConsentStateDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConsentStateDto build() => _build();

  _$ConsentStateDto _build() {
    final _$result = _$v ??
        _$ConsentStateDto._(
          staffId: BuiltValueNullFieldError.checkNotNull(
              staffId, r'ConsentStateDto', 'staffId'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'ConsentStateDto', 'status'),
          needsAnswer: BuiltValueNullFieldError.checkNotNull(
              needsAnswer, r'ConsentStateDto', 'needsAnswer'),
          hasConsent: BuiltValueNullFieldError.checkNotNull(
              hasConsent, r'ConsentStateDto', 'hasConsent'),
          currentVersion: BuiltValueNullFieldError.checkNotNull(
              currentVersion, r'ConsentStateDto', 'currentVersion'),
          answeredVersion: answeredVersion,
          method: method,
          paperRef: paperRef,
          decidedAt: decidedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
