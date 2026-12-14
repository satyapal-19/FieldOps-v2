// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_staff_row_result_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ImportStaffRowResultDtoStatusEnum
    _$importStaffRowResultDtoStatusEnum_CREATED =
    const ImportStaffRowResultDtoStatusEnum._('CREATED');
const ImportStaffRowResultDtoStatusEnum
    _$importStaffRowResultDtoStatusEnum_EXISTS =
    const ImportStaffRowResultDtoStatusEnum._('EXISTS');
const ImportStaffRowResultDtoStatusEnum
    _$importStaffRowResultDtoStatusEnum_FAILED =
    const ImportStaffRowResultDtoStatusEnum._('FAILED');

ImportStaffRowResultDtoStatusEnum _$importStaffRowResultDtoStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'CREATED':
      return _$importStaffRowResultDtoStatusEnum_CREATED;
    case 'EXISTS':
      return _$importStaffRowResultDtoStatusEnum_EXISTS;
    case 'FAILED':
      return _$importStaffRowResultDtoStatusEnum_FAILED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImportStaffRowResultDtoStatusEnum>
    _$importStaffRowResultDtoStatusEnumValues = BuiltSet<
        ImportStaffRowResultDtoStatusEnum>(const <ImportStaffRowResultDtoStatusEnum>[
  _$importStaffRowResultDtoStatusEnum_CREATED,
  _$importStaffRowResultDtoStatusEnum_EXISTS,
  _$importStaffRowResultDtoStatusEnum_FAILED,
]);

Serializer<ImportStaffRowResultDtoStatusEnum>
    _$importStaffRowResultDtoStatusEnumSerializer =
    _$ImportStaffRowResultDtoStatusEnumSerializer();

class _$ImportStaffRowResultDtoStatusEnumSerializer
    implements PrimitiveSerializer<ImportStaffRowResultDtoStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CREATED': 'CREATED',
    'EXISTS': 'EXISTS',
    'FAILED': 'FAILED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CREATED': 'CREATED',
    'EXISTS': 'EXISTS',
    'FAILED': 'FAILED',
  };

  @override
  final Iterable<Type> types = const <Type>[ImportStaffRowResultDtoStatusEnum];
  @override
  final String wireName = 'ImportStaffRowResultDtoStatusEnum';

  @override
  Object serialize(
          Serializers serializers, ImportStaffRowResultDtoStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ImportStaffRowResultDtoStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ImportStaffRowResultDtoStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ImportStaffRowResultDto extends ImportStaffRowResultDto {
  @override
  final num row;
  @override
  final String employeeCode;
  @override
  final ImportStaffRowResultDtoStatusEnum status;
  @override
  final String? code;
  @override
  final String? reason;
  @override
  final String? staffId;

  factory _$ImportStaffRowResultDto(
          [void Function(ImportStaffRowResultDtoBuilder)? updates]) =>
      (ImportStaffRowResultDtoBuilder()..update(updates))._build();

  _$ImportStaffRowResultDto._(
      {required this.row,
      required this.employeeCode,
      required this.status,
      this.code,
      this.reason,
      this.staffId})
      : super._();
  @override
  ImportStaffRowResultDto rebuild(
          void Function(ImportStaffRowResultDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportStaffRowResultDtoBuilder toBuilder() =>
      ImportStaffRowResultDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportStaffRowResultDto &&
        row == other.row &&
        employeeCode == other.employeeCode &&
        status == other.status &&
        code == other.code &&
        reason == other.reason &&
        staffId == other.staffId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, row.hashCode);
    _$hash = $jc(_$hash, employeeCode.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, staffId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportStaffRowResultDto')
          ..add('row', row)
          ..add('employeeCode', employeeCode)
          ..add('status', status)
          ..add('code', code)
          ..add('reason', reason)
          ..add('staffId', staffId))
        .toString();
  }
}

class ImportStaffRowResultDtoBuilder
    implements
        Builder<ImportStaffRowResultDto, ImportStaffRowResultDtoBuilder> {
  _$ImportStaffRowResultDto? _$v;

  num? _row;
  num? get row => _$this._row;
  set row(num? row) => _$this._row = row;

  String? _employeeCode;
  String? get employeeCode => _$this._employeeCode;
  set employeeCode(String? employeeCode) => _$this._employeeCode = employeeCode;

  ImportStaffRowResultDtoStatusEnum? _status;
  ImportStaffRowResultDtoStatusEnum? get status => _$this._status;
  set status(ImportStaffRowResultDtoStatusEnum? status) =>
      _$this._status = status;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  String? _staffId;
  String? get staffId => _$this._staffId;
  set staffId(String? staffId) => _$this._staffId = staffId;

  ImportStaffRowResultDtoBuilder() {
    ImportStaffRowResultDto._defaults(this);
  }

  ImportStaffRowResultDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _row = $v.row;
      _employeeCode = $v.employeeCode;
      _status = $v.status;
      _code = $v.code;
      _reason = $v.reason;
      _staffId = $v.staffId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportStaffRowResultDto other) {
    _$v = other as _$ImportStaffRowResultDto;
  }

  @override
  void update(void Function(ImportStaffRowResultDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportStaffRowResultDto build() => _build();

  _$ImportStaffRowResultDto _build() {
    final _$result = _$v ??
        _$ImportStaffRowResultDto._(
          row: BuiltValueNullFieldError.checkNotNull(
              row, r'ImportStaffRowResultDto', 'row'),
          employeeCode: BuiltValueNullFieldError.checkNotNull(
              employeeCode, r'ImportStaffRowResultDto', 'employeeCode'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'ImportStaffRowResultDto', 'status'),
          code: code,
          reason: reason,
          staffId: staffId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
