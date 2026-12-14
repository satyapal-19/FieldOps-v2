// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_notice_section_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyNoticeSectionDto extends PrivacyNoticeSectionDto {
  @override
  final String key;
  @override
  final String heading;
  @override
  final String body;

  factory _$PrivacyNoticeSectionDto(
          [void Function(PrivacyNoticeSectionDtoBuilder)? updates]) =>
      (PrivacyNoticeSectionDtoBuilder()..update(updates))._build();

  _$PrivacyNoticeSectionDto._(
      {required this.key, required this.heading, required this.body})
      : super._();
  @override
  PrivacyNoticeSectionDto rebuild(
          void Function(PrivacyNoticeSectionDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PrivacyNoticeSectionDtoBuilder toBuilder() =>
      PrivacyNoticeSectionDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyNoticeSectionDto &&
        key == other.key &&
        heading == other.heading &&
        body == other.body;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, key.hashCode);
    _$hash = $jc(_$hash, heading.hashCode);
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyNoticeSectionDto')
          ..add('key', key)
          ..add('heading', heading)
          ..add('body', body))
        .toString();
  }
}

class PrivacyNoticeSectionDtoBuilder
    implements
        Builder<PrivacyNoticeSectionDto, PrivacyNoticeSectionDtoBuilder> {
  _$PrivacyNoticeSectionDto? _$v;

  String? _key;
  String? get key => _$this._key;
  set key(String? key) => _$this._key = key;

  String? _heading;
  String? get heading => _$this._heading;
  set heading(String? heading) => _$this._heading = heading;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  PrivacyNoticeSectionDtoBuilder() {
    PrivacyNoticeSectionDto._defaults(this);
  }

  PrivacyNoticeSectionDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _key = $v.key;
      _heading = $v.heading;
      _body = $v.body;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyNoticeSectionDto other) {
    _$v = other as _$PrivacyNoticeSectionDto;
  }

  @override
  void update(void Function(PrivacyNoticeSectionDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyNoticeSectionDto build() => _build();

  _$PrivacyNoticeSectionDto _build() {
    final _$result = _$v ??
        _$PrivacyNoticeSectionDto._(
          key: BuiltValueNullFieldError.checkNotNull(
              key, r'PrivacyNoticeSectionDto', 'key'),
          heading: BuiltValueNullFieldError.checkNotNull(
              heading, r'PrivacyNoticeSectionDto', 'heading'),
          body: BuiltValueNullFieldError.checkNotNull(
              body, r'PrivacyNoticeSectionDto', 'body'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
