// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_notice_text_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PrivacyNoticeTextDtoLanguageEnum _$privacyNoticeTextDtoLanguageEnum_mr =
    const PrivacyNoticeTextDtoLanguageEnum._('mr');
const PrivacyNoticeTextDtoLanguageEnum _$privacyNoticeTextDtoLanguageEnum_hi =
    const PrivacyNoticeTextDtoLanguageEnum._('hi');
const PrivacyNoticeTextDtoLanguageEnum _$privacyNoticeTextDtoLanguageEnum_en =
    const PrivacyNoticeTextDtoLanguageEnum._('en');
const PrivacyNoticeTextDtoLanguageEnum _$privacyNoticeTextDtoLanguageEnum_kn =
    const PrivacyNoticeTextDtoLanguageEnum._('kn');

PrivacyNoticeTextDtoLanguageEnum _$privacyNoticeTextDtoLanguageEnumValueOf(
    String name) {
  switch (name) {
    case 'mr':
      return _$privacyNoticeTextDtoLanguageEnum_mr;
    case 'hi':
      return _$privacyNoticeTextDtoLanguageEnum_hi;
    case 'en':
      return _$privacyNoticeTextDtoLanguageEnum_en;
    case 'kn':
      return _$privacyNoticeTextDtoLanguageEnum_kn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PrivacyNoticeTextDtoLanguageEnum>
    _$privacyNoticeTextDtoLanguageEnumValues = BuiltSet<
        PrivacyNoticeTextDtoLanguageEnum>(const <PrivacyNoticeTextDtoLanguageEnum>[
  _$privacyNoticeTextDtoLanguageEnum_mr,
  _$privacyNoticeTextDtoLanguageEnum_hi,
  _$privacyNoticeTextDtoLanguageEnum_en,
  _$privacyNoticeTextDtoLanguageEnum_kn,
]);

Serializer<PrivacyNoticeTextDtoLanguageEnum>
    _$privacyNoticeTextDtoLanguageEnumSerializer =
    _$PrivacyNoticeTextDtoLanguageEnumSerializer();

class _$PrivacyNoticeTextDtoLanguageEnumSerializer
    implements PrimitiveSerializer<PrivacyNoticeTextDtoLanguageEnum> {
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
  final Iterable<Type> types = const <Type>[PrivacyNoticeTextDtoLanguageEnum];
  @override
  final String wireName = 'PrivacyNoticeTextDtoLanguageEnum';

  @override
  Object serialize(
          Serializers serializers, PrivacyNoticeTextDtoLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PrivacyNoticeTextDtoLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PrivacyNoticeTextDtoLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PrivacyNoticeTextDto extends PrivacyNoticeTextDto {
  @override
  final PrivacyNoticeTextDtoLanguageEnum language;
  @override
  final String title;
  @override
  final BuiltList<PrivacyNoticeSectionDto> sections;
  @override
  final String consent;

  factory _$PrivacyNoticeTextDto(
          [void Function(PrivacyNoticeTextDtoBuilder)? updates]) =>
      (PrivacyNoticeTextDtoBuilder()..update(updates))._build();

  _$PrivacyNoticeTextDto._(
      {required this.language,
      required this.title,
      required this.sections,
      required this.consent})
      : super._();
  @override
  PrivacyNoticeTextDto rebuild(
          void Function(PrivacyNoticeTextDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PrivacyNoticeTextDtoBuilder toBuilder() =>
      PrivacyNoticeTextDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyNoticeTextDto &&
        language == other.language &&
        title == other.title &&
        sections == other.sections &&
        consent == other.consent;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, sections.hashCode);
    _$hash = $jc(_$hash, consent.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyNoticeTextDto')
          ..add('language', language)
          ..add('title', title)
          ..add('sections', sections)
          ..add('consent', consent))
        .toString();
  }
}

class PrivacyNoticeTextDtoBuilder
    implements Builder<PrivacyNoticeTextDto, PrivacyNoticeTextDtoBuilder> {
  _$PrivacyNoticeTextDto? _$v;

  PrivacyNoticeTextDtoLanguageEnum? _language;
  PrivacyNoticeTextDtoLanguageEnum? get language => _$this._language;
  set language(PrivacyNoticeTextDtoLanguageEnum? language) =>
      _$this._language = language;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<PrivacyNoticeSectionDto>? _sections;
  ListBuilder<PrivacyNoticeSectionDto> get sections =>
      _$this._sections ??= ListBuilder<PrivacyNoticeSectionDto>();
  set sections(ListBuilder<PrivacyNoticeSectionDto>? sections) =>
      _$this._sections = sections;

  String? _consent;
  String? get consent => _$this._consent;
  set consent(String? consent) => _$this._consent = consent;

  PrivacyNoticeTextDtoBuilder() {
    PrivacyNoticeTextDto._defaults(this);
  }

  PrivacyNoticeTextDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _language = $v.language;
      _title = $v.title;
      _sections = $v.sections.toBuilder();
      _consent = $v.consent;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyNoticeTextDto other) {
    _$v = other as _$PrivacyNoticeTextDto;
  }

  @override
  void update(void Function(PrivacyNoticeTextDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyNoticeTextDto build() => _build();

  _$PrivacyNoticeTextDto _build() {
    _$PrivacyNoticeTextDto _$result;
    try {
      _$result = _$v ??
          _$PrivacyNoticeTextDto._(
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'PrivacyNoticeTextDto', 'language'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'PrivacyNoticeTextDto', 'title'),
            sections: sections.build(),
            consent: BuiltValueNullFieldError.checkNotNull(
                consent, r'PrivacyNoticeTextDto', 'consent'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sections';
        sections.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PrivacyNoticeTextDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
