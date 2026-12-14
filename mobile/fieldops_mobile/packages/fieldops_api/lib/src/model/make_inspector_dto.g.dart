// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'make_inspector_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MakeInspectorDto extends MakeInspectorDto {
  @override
  final num expectedVersion;

  factory _$MakeInspectorDto(
          [void Function(MakeInspectorDtoBuilder)? updates]) =>
      (MakeInspectorDtoBuilder()..update(updates))._build();

  _$MakeInspectorDto._({required this.expectedVersion}) : super._();
  @override
  MakeInspectorDto rebuild(void Function(MakeInspectorDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MakeInspectorDtoBuilder toBuilder() =>
      MakeInspectorDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MakeInspectorDto &&
        expectedVersion == other.expectedVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expectedVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MakeInspectorDto')
          ..add('expectedVersion', expectedVersion))
        .toString();
  }
}

class MakeInspectorDtoBuilder
    implements Builder<MakeInspectorDto, MakeInspectorDtoBuilder> {
  _$MakeInspectorDto? _$v;

  num? _expectedVersion;
  num? get expectedVersion => _$this._expectedVersion;
  set expectedVersion(num? expectedVersion) =>
      _$this._expectedVersion = expectedVersion;

  MakeInspectorDtoBuilder() {
    MakeInspectorDto._defaults(this);
  }

  MakeInspectorDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expectedVersion = $v.expectedVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MakeInspectorDto other) {
    _$v = other as _$MakeInspectorDto;
  }

  @override
  void update(void Function(MakeInspectorDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MakeInspectorDto build() => _build();

  _$MakeInspectorDto _build() {
    final _$result = _$v ??
        _$MakeInspectorDto._(
          expectedVersion: BuiltValueNullFieldError.checkNotNull(
              expectedVersion, r'MakeInspectorDto', 'expectedVersion'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
