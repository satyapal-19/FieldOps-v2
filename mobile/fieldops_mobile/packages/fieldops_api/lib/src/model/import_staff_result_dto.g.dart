// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_staff_result_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportStaffResultDto extends ImportStaffResultDto {
  @override
  final num created;
  @override
  final num existing;
  @override
  final num failed;
  @override
  final BuiltList<ImportStaffRowResultDto> results;

  factory _$ImportStaffResultDto(
          [void Function(ImportStaffResultDtoBuilder)? updates]) =>
      (ImportStaffResultDtoBuilder()..update(updates))._build();

  _$ImportStaffResultDto._(
      {required this.created,
      required this.existing,
      required this.failed,
      required this.results})
      : super._();
  @override
  ImportStaffResultDto rebuild(
          void Function(ImportStaffResultDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportStaffResultDtoBuilder toBuilder() =>
      ImportStaffResultDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportStaffResultDto &&
        created == other.created &&
        existing == other.existing &&
        failed == other.failed &&
        results == other.results;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, created.hashCode);
    _$hash = $jc(_$hash, existing.hashCode);
    _$hash = $jc(_$hash, failed.hashCode);
    _$hash = $jc(_$hash, results.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportStaffResultDto')
          ..add('created', created)
          ..add('existing', existing)
          ..add('failed', failed)
          ..add('results', results))
        .toString();
  }
}

class ImportStaffResultDtoBuilder
    implements Builder<ImportStaffResultDto, ImportStaffResultDtoBuilder> {
  _$ImportStaffResultDto? _$v;

  num? _created;
  num? get created => _$this._created;
  set created(num? created) => _$this._created = created;

  num? _existing;
  num? get existing => _$this._existing;
  set existing(num? existing) => _$this._existing = existing;

  num? _failed;
  num? get failed => _$this._failed;
  set failed(num? failed) => _$this._failed = failed;

  ListBuilder<ImportStaffRowResultDto>? _results;
  ListBuilder<ImportStaffRowResultDto> get results =>
      _$this._results ??= ListBuilder<ImportStaffRowResultDto>();
  set results(ListBuilder<ImportStaffRowResultDto>? results) =>
      _$this._results = results;

  ImportStaffResultDtoBuilder() {
    ImportStaffResultDto._defaults(this);
  }

  ImportStaffResultDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _created = $v.created;
      _existing = $v.existing;
      _failed = $v.failed;
      _results = $v.results.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportStaffResultDto other) {
    _$v = other as _$ImportStaffResultDto;
  }

  @override
  void update(void Function(ImportStaffResultDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportStaffResultDto build() => _build();

  _$ImportStaffResultDto _build() {
    _$ImportStaffResultDto _$result;
    try {
      _$result = _$v ??
          _$ImportStaffResultDto._(
            created: BuiltValueNullFieldError.checkNotNull(
                created, r'ImportStaffResultDto', 'created'),
            existing: BuiltValueNullFieldError.checkNotNull(
                existing, r'ImportStaffResultDto', 'existing'),
            failed: BuiltValueNullFieldError.checkNotNull(
                failed, r'ImportStaffResultDto', 'failed'),
            results: results.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'results';
        results.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ImportStaffResultDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
