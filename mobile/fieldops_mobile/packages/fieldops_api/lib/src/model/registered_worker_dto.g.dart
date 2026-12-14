// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'registered_worker_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RegisteredWorkerDto extends RegisteredWorkerDto {
  @override
  final StaffProfileDto staff;
  @override
  final bool placedToday;

  factory _$RegisteredWorkerDto(
          [void Function(RegisteredWorkerDtoBuilder)? updates]) =>
      (RegisteredWorkerDtoBuilder()..update(updates))._build();

  _$RegisteredWorkerDto._({required this.staff, required this.placedToday})
      : super._();
  @override
  RegisteredWorkerDto rebuild(
          void Function(RegisteredWorkerDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RegisteredWorkerDtoBuilder toBuilder() =>
      RegisteredWorkerDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RegisteredWorkerDto &&
        staff == other.staff &&
        placedToday == other.placedToday;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, staff.hashCode);
    _$hash = $jc(_$hash, placedToday.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RegisteredWorkerDto')
          ..add('staff', staff)
          ..add('placedToday', placedToday))
        .toString();
  }
}

class RegisteredWorkerDtoBuilder
    implements Builder<RegisteredWorkerDto, RegisteredWorkerDtoBuilder> {
  _$RegisteredWorkerDto? _$v;

  StaffProfileDtoBuilder? _staff;
  StaffProfileDtoBuilder get staff =>
      _$this._staff ??= StaffProfileDtoBuilder();
  set staff(StaffProfileDtoBuilder? staff) => _$this._staff = staff;

  bool? _placedToday;
  bool? get placedToday => _$this._placedToday;
  set placedToday(bool? placedToday) => _$this._placedToday = placedToday;

  RegisteredWorkerDtoBuilder() {
    RegisteredWorkerDto._defaults(this);
  }

  RegisteredWorkerDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _staff = $v.staff.toBuilder();
      _placedToday = $v.placedToday;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RegisteredWorkerDto other) {
    _$v = other as _$RegisteredWorkerDto;
  }

  @override
  void update(void Function(RegisteredWorkerDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RegisteredWorkerDto build() => _build();

  _$RegisteredWorkerDto _build() {
    _$RegisteredWorkerDto _$result;
    try {
      _$result = _$v ??
          _$RegisteredWorkerDto._(
            staff: staff.build(),
            placedToday: BuiltValueNullFieldError.checkNotNull(
                placedToday, r'RegisteredWorkerDto', 'placedToday'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'staff';
        staff.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RegisteredWorkerDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
