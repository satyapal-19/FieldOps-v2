// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_notice_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyNoticeDto extends PrivacyNoticeDto {
  @override
  final num version;
  @override
  final String publishedOn;
  @override
  final String? contactName;
  @override
  final String? contactPhone;
  @override
  final String? contactEmail;
  @override
  final BuiltList<PrivacyNoticeTextDto> texts;

  factory _$PrivacyNoticeDto(
          [void Function(PrivacyNoticeDtoBuilder)? updates]) =>
      (PrivacyNoticeDtoBuilder()..update(updates))._build();

  _$PrivacyNoticeDto._(
      {required this.version,
      required this.publishedOn,
      this.contactName,
      this.contactPhone,
      this.contactEmail,
      required this.texts})
      : super._();
  @override
  PrivacyNoticeDto rebuild(void Function(PrivacyNoticeDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PrivacyNoticeDtoBuilder toBuilder() =>
      PrivacyNoticeDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyNoticeDto &&
        version == other.version &&
        publishedOn == other.publishedOn &&
        contactName == other.contactName &&
        contactPhone == other.contactPhone &&
        contactEmail == other.contactEmail &&
        texts == other.texts;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, publishedOn.hashCode);
    _$hash = $jc(_$hash, contactName.hashCode);
    _$hash = $jc(_$hash, contactPhone.hashCode);
    _$hash = $jc(_$hash, contactEmail.hashCode);
    _$hash = $jc(_$hash, texts.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyNoticeDto')
          ..add('version', version)
          ..add('publishedOn', publishedOn)
          ..add('contactName', contactName)
          ..add('contactPhone', contactPhone)
          ..add('contactEmail', contactEmail)
          ..add('texts', texts))
        .toString();
  }
}

class PrivacyNoticeDtoBuilder
    implements Builder<PrivacyNoticeDto, PrivacyNoticeDtoBuilder> {
  _$PrivacyNoticeDto? _$v;

  num? _version;
  num? get version => _$this._version;
  set version(num? version) => _$this._version = version;

  String? _publishedOn;
  String? get publishedOn => _$this._publishedOn;
  set publishedOn(String? publishedOn) => _$this._publishedOn = publishedOn;

  String? _contactName;
  String? get contactName => _$this._contactName;
  set contactName(String? contactName) => _$this._contactName = contactName;

  String? _contactPhone;
  String? get contactPhone => _$this._contactPhone;
  set contactPhone(String? contactPhone) => _$this._contactPhone = contactPhone;

  String? _contactEmail;
  String? get contactEmail => _$this._contactEmail;
  set contactEmail(String? contactEmail) => _$this._contactEmail = contactEmail;

  ListBuilder<PrivacyNoticeTextDto>? _texts;
  ListBuilder<PrivacyNoticeTextDto> get texts =>
      _$this._texts ??= ListBuilder<PrivacyNoticeTextDto>();
  set texts(ListBuilder<PrivacyNoticeTextDto>? texts) => _$this._texts = texts;

  PrivacyNoticeDtoBuilder() {
    PrivacyNoticeDto._defaults(this);
  }

  PrivacyNoticeDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _publishedOn = $v.publishedOn;
      _contactName = $v.contactName;
      _contactPhone = $v.contactPhone;
      _contactEmail = $v.contactEmail;
      _texts = $v.texts.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyNoticeDto other) {
    _$v = other as _$PrivacyNoticeDto;
  }

  @override
  void update(void Function(PrivacyNoticeDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyNoticeDto build() => _build();

  _$PrivacyNoticeDto _build() {
    _$PrivacyNoticeDto _$result;
    try {
      _$result = _$v ??
          _$PrivacyNoticeDto._(
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'PrivacyNoticeDto', 'version'),
            publishedOn: BuiltValueNullFieldError.checkNotNull(
                publishedOn, r'PrivacyNoticeDto', 'publishedOn'),
            contactName: contactName,
            contactPhone: contactPhone,
            contactEmail: contactEmail,
            texts: texts.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'texts';
        texts.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PrivacyNoticeDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
