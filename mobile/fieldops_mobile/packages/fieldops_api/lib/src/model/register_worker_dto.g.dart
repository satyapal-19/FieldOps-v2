// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_worker_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RegisterWorkerDto extends RegisterWorkerDto {
  @override
  final String employeeCode;
  @override
  final String fullName;
  @override
  final String? fullNameMr;
  @override
  final String phone;
  @override
  final String? department;
  @override
  final String? shiftStart;
  @override
  final String? shiftEnd;
  @override
  final String? inspectorId;

  factory _$RegisterWorkerDto(
          [void Function(RegisterWorkerDtoBuilder)? updates]) =>
      (RegisterWorkerDtoBuilder()..update(updates))._build();

  _$RegisterWorkerDto._(
      {required this.employeeCode,
      required this.fullName,
      this.fullNameMr,
      required this.phone,
      this.department,
      this.shiftStart,
      this.shiftEnd,
      this.inspectorId})
      : super._();
  @override
  RegisterWorkerDto rebuild(void Function(RegisterWorkerDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RegisterWorkerDtoBuilder toBuilder() =>
      RegisterWorkerDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RegisterWorkerDto &&
        employeeCode == other.employeeCode &&
        fullName == other.fullName &&
        fullNameMr == other.fullNameMr &&
        phone == other.phone &&
        department == other.department &&
        shiftStart == other.shiftStart &&
        shiftEnd == other.shiftEnd &&
        inspectorId == other.inspectorId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, employeeCode.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, fullNameMr.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, department.hashCode);
    _$hash = $jc(_$hash, shiftStart.hashCode);
    _$hash = $jc(_$hash, shiftEnd.hashCode);
    _$hash = $jc(_$hash, inspectorId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RegisterWorkerDto')
          ..add('employeeCode', employeeCode)
          ..add('fullName', fullName)
          ..add('fullNameMr', fullNameMr)
          ..add('phone', phone)
          ..add('department', department)
          ..add('shiftStart', shiftStart)
          ..add('shiftEnd', shiftEnd)
          ..add('inspectorId', inspectorId))
        .toString();
  }
}

class RegisterWorkerDtoBuilder
    implements Builder<RegisterWorkerDto, RegisterWorkerDtoBuilder> {
  _$RegisterWorkerDto? _$v;

  String? _employeeCode;
  String? get employeeCode => _$this._employeeCode;
  set employeeCode(String? employeeCode) => _$this._employeeCode = employeeCode;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  String? _fullNameMr;
  String? get fullNameMr => _$this._fullNameMr;
  set fullNameMr(String? fullNameMr) => _$this._fullNameMr = fullNameMr;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _department;
  String? get department => _$this._department;
  set department(String? department) => _$this._department = department;

  String? _shiftStart;
  String? get shiftStart => _$this._shiftStart;
  set shiftStart(String? shiftStart) => _$this._shiftStart = shiftStart;

  String? _shiftEnd;
  String? get shiftEnd => _$this._shiftEnd;
  set shiftEnd(String? shiftEnd) => _$this._shiftEnd = shiftEnd;

  String? _inspectorId;
  String? get inspectorId => _$this._inspectorId;
  set inspectorId(String? inspectorId) => _$this._inspectorId = inspectorId;

  RegisterWorkerDtoBuilder() {
    RegisterWorkerDto._defaults(this);
  }

  RegisterWorkerDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _employeeCode = $v.employeeCode;
      _fullName = $v.fullName;
      _fullNameMr = $v.fullNameMr;
      _phone = $v.phone;
      _department = $v.department;
      _shiftStart = $v.shiftStart;
      _shiftEnd = $v.shiftEnd;
      _inspectorId = $v.inspectorId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RegisterWorkerDto other) {
    _$v = other as _$RegisterWorkerDto;
  }

  @override
  void update(void Function(RegisterWorkerDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RegisterWorkerDto build() => _build();

  _$RegisterWorkerDto _build() {
    final _$result = _$v ??
        _$RegisterWorkerDto._(
          employeeCode: BuiltValueNullFieldError.checkNotNull(
              employeeCode, r'RegisterWorkerDto', 'employeeCode'),
          fullName: BuiltValueNullFieldError.checkNotNull(
              fullName, r'RegisterWorkerDto', 'fullName'),
          fullNameMr: fullNameMr,
          phone: BuiltValueNullFieldError.checkNotNull(
              phone, r'RegisterWorkerDto', 'phone'),
          department: department,
          shiftStart: shiftStart,
          shiftEnd: shiftEnd,
          inspectorId: inspectorId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
