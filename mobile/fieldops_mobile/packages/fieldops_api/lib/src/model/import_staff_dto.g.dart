// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_staff_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportStaffDto extends ImportStaffDto {
  @override
  final BuiltList<ImportStaffRowDto> rows;

  factory _$ImportStaffDto([void Function(ImportStaffDtoBuilder)? updates]) =>
      (ImportStaffDtoBuilder()..update(updates))._build();

  _$ImportStaffDto._({required this.rows}) : super._();
  @override
  ImportStaffDto rebuild(void Function(ImportStaffDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportStaffDtoBuilder toBuilder() => ImportStaffDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportStaffDto && rows == other.rows;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rows.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportStaffDto')..add('rows', rows))
        .toString();
  }
}

class ImportStaffDtoBuilder
    implements Builder<ImportStaffDto, ImportStaffDtoBuilder> {
  _$ImportStaffDto? _$v;

  ListBuilder<ImportStaffRowDto>? _rows;
  ListBuilder<ImportStaffRowDto> get rows =>
      _$this._rows ??= ListBuilder<ImportStaffRowDto>();
  set rows(ListBuilder<ImportStaffRowDto>? rows) => _$this._rows = rows;

  ImportStaffDtoBuilder() {
    ImportStaffDto._defaults(this);
  }

  ImportStaffDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rows = $v.rows.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportStaffDto other) {
    _$v = other as _$ImportStaffDto;
  }

  @override
  void update(void Function(ImportStaffDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportStaffDto build() => _build();

  _$ImportStaffDto _build() {
    _$ImportStaffDto _$result;
    try {
      _$result = _$v ??
          _$ImportStaffDto._(
            rows: rows.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'rows';
        rows.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ImportStaffDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
