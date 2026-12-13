// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_staff_row_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportStaffRowDto extends ImportStaffRowDto {
  @override
  final String employeeCode;
  @override
  final String fullName;
  @override
  final String? fullNameMr;
  @override
  final String phone;
  @override
  final String role;
  @override
  final String? wardCode;
  @override
  final String? officeCode;
  @override
  final String? reportsToCode;
  @override
  final String? department;
  @override
  final String? shiftStart;
  @override
  final String? shiftEnd;
  @override
  final String? initialPassword;

  factory _$ImportStaffRowDto(
          [void Function(ImportStaffRowDtoBuilder)? updates]) =>
      (ImportStaffRowDtoBuilder()..update(updates))._build();

  _$ImportStaffRowDto._(
      {required this.employeeCode,
      required this.fullName,
      this.fullNameMr,
      required this.phone,
      required this.role,
      this.wardCode,
      this.officeCode,
      this.reportsToCode,
      this.department,
      this.shiftStart,
      this.shiftEnd,
      this.initialPassword})
      : super._();
  @override
  ImportStaffRowDto rebuild(void Function(ImportStaffRowDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportStaffRowDtoBuilder toBuilder() =>
      ImportStaffRowDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportStaffRowDto &&
        employeeCode == other.employeeCode &&
        fullName == other.fullName &&
        fullNameMr == other.fullNameMr &&
        phone == other.phone &&
        role == other.role &&
        wardCode == other.wardCode &&
        officeCode == other.officeCode &&
        reportsToCode == other.reportsToCode &&
        department == other.department &&
        shiftStart == other.shiftStart &&
        shiftEnd == other.shiftEnd &&
        initialPassword == other.initialPassword;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, employeeCode.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jc(_$hash, fullNameMr.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, wardCode.hashCode);
    _$hash = $jc(_$hash, officeCode.hashCode);
    _$hash = $jc(_$hash, reportsToCode.hashCode);
    _$hash = $jc(_$hash, department.hashCode);
    _$hash = $jc(_$hash, shiftStart.hashCode);
    _$hash = $jc(_$hash, shiftEnd.hashCode);
    _$hash = $jc(_$hash, initialPassword.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportStaffRowDto')
          ..add('employeeCode', employeeCode)
          ..add('fullName', fullName)
          ..add('fullNameMr', fullNameMr)
          ..add('phone', phone)
          ..add('role', role)
          ..add('wardCode', wardCode)
          ..add('officeCode', officeCode)
          ..add('reportsToCode', reportsToCode)
          ..add('department', department)
          ..add('shiftStart', shiftStart)
          ..add('shiftEnd', shiftEnd)
          ..add('initialPassword', initialPassword))
        .toString();
  }
}

class ImportStaffRowDtoBuilder
    implements Builder<ImportStaffRowDto, ImportStaffRowDtoBuilder> {
  _$ImportStaffRowDto? _$v;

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

  String? _role;
  String? get role => _$this._role;
  set role(String? role) => _$this._role = role;

  String? _wardCode;
  String? get wardCode => _$this._wardCode;
  set wardCode(String? wardCode) => _$this._wardCode = wardCode;

  String? _officeCode;
  String? get officeCode => _$this._officeCode;
  set officeCode(String? officeCode) => _$this._officeCode = officeCode;

  String? _reportsToCode;
  String? get reportsToCode => _$this._reportsToCode;
  set reportsToCode(String? reportsToCode) =>
      _$this._reportsToCode = reportsToCode;

  String? _department;
  String? get department => _$this._department;
  set department(String? department) => _$this._department = department;

  String? _shiftStart;
  String? get shiftStart => _$this._shiftStart;
  set shiftStart(String? shiftStart) => _$this._shiftStart = shiftStart;

  String? _shiftEnd;
  String? get shiftEnd => _$this._shiftEnd;
  set shiftEnd(String? shiftEnd) => _$this._shiftEnd = shiftEnd;

  String? _initialPassword;
  String? get initialPassword => _$this._initialPassword;
  set initialPassword(String? initialPassword) =>
      _$this._initialPassword = initialPassword;

  ImportStaffRowDtoBuilder() {
    ImportStaffRowDto._defaults(this);
  }

  ImportStaffRowDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _employeeCode = $v.employeeCode;
      _fullName = $v.fullName;
      _fullNameMr = $v.fullNameMr;
      _phone = $v.phone;
      _role = $v.role;
      _wardCode = $v.wardCode;
      _officeCode = $v.officeCode;
      _reportsToCode = $v.reportsToCode;
      _department = $v.department;
      _shiftStart = $v.shiftStart;
      _shiftEnd = $v.shiftEnd;
      _initialPassword = $v.initialPassword;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportStaffRowDto other) {
    _$v = other as _$ImportStaffRowDto;
  }

  @override
  void update(void Function(ImportStaffRowDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportStaffRowDto build() => _build();

  _$ImportStaffRowDto _build() {
    final _$result = _$v ??
        _$ImportStaffRowDto._(
          employeeCode: BuiltValueNullFieldError.checkNotNull(
              employeeCode, r'ImportStaffRowDto', 'employeeCode'),
          fullName: BuiltValueNullFieldError.checkNotNull(
              fullName, r'ImportStaffRowDto', 'fullName'),
          fullNameMr: fullNameMr,
          phone: BuiltValueNullFieldError.checkNotNull(
              phone, r'ImportStaffRowDto', 'phone'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'ImportStaffRowDto', 'role'),
          wardCode: wardCode,
          officeCode: officeCode,
          reportsToCode: reportsToCode,
          department: department,
          shiftStart: shiftStart,
          shiftEnd: shiftEnd,
          initialPassword: initialPassword,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
