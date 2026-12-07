// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extinction_coefficient.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExtinctionCoefficient extends ExtinctionCoefficient {
  @override
  final num coefficient;
  @override
  final num abs01Percent;

  factory _$ExtinctionCoefficient(
          [void Function(ExtinctionCoefficientBuilder)? updates]) =>
      (ExtinctionCoefficientBuilder()..update(updates))._build();

  _$ExtinctionCoefficient._(
      {required this.coefficient, required this.abs01Percent})
      : super._();
  @override
  ExtinctionCoefficient rebuild(
          void Function(ExtinctionCoefficientBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExtinctionCoefficientBuilder toBuilder() =>
      ExtinctionCoefficientBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExtinctionCoefficient &&
        coefficient == other.coefficient &&
        abs01Percent == other.abs01Percent;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, coefficient.hashCode);
    _$hash = $jc(_$hash, abs01Percent.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExtinctionCoefficient')
          ..add('coefficient', coefficient)
          ..add('abs01Percent', abs01Percent))
        .toString();
  }
}

class ExtinctionCoefficientBuilder
    implements Builder<ExtinctionCoefficient, ExtinctionCoefficientBuilder> {
  _$ExtinctionCoefficient? _$v;

  num? _coefficient;
  num? get coefficient => _$this._coefficient;
  set coefficient(num? coefficient) => _$this._coefficient = coefficient;

  num? _abs01Percent;
  num? get abs01Percent => _$this._abs01Percent;
  set abs01Percent(num? abs01Percent) => _$this._abs01Percent = abs01Percent;

  ExtinctionCoefficientBuilder() {
    ExtinctionCoefficient._defaults(this);
  }

  ExtinctionCoefficientBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _coefficient = $v.coefficient;
      _abs01Percent = $v.abs01Percent;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExtinctionCoefficient other) {
    _$v = other as _$ExtinctionCoefficient;
  }

  @override
  void update(void Function(ExtinctionCoefficientBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExtinctionCoefficient build() => _build();

  _$ExtinctionCoefficient _build() {
    final _$result = _$v ??
        _$ExtinctionCoefficient._(
          coefficient: BuiltValueNullFieldError.checkNotNull(
              coefficient, r'ExtinctionCoefficient', 'coefficient'),
          abs01Percent: BuiltValueNullFieldError.checkNotNull(
              abs01Percent, r'ExtinctionCoefficient', 'abs01Percent'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
