// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'half_life.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HalfLife extends HalfLife {
  @override
  final num? hours;
  @override
  final bool? isLowerBound;

  factory _$HalfLife([void Function(HalfLifeBuilder)? updates]) =>
      (HalfLifeBuilder()..update(updates))._build();

  _$HalfLife._({this.hours, this.isLowerBound}) : super._();
  @override
  HalfLife rebuild(void Function(HalfLifeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HalfLifeBuilder toBuilder() => HalfLifeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HalfLife &&
        hours == other.hours &&
        isLowerBound == other.isLowerBound;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, hours.hashCode);
    _$hash = $jc(_$hash, isLowerBound.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HalfLife')
          ..add('hours', hours)
          ..add('isLowerBound', isLowerBound))
        .toString();
  }
}

class HalfLifeBuilder implements Builder<HalfLife, HalfLifeBuilder> {
  _$HalfLife? _$v;

  num? _hours;
  num? get hours => _$this._hours;
  set hours(num? hours) => _$this._hours = hours;

  bool? _isLowerBound;
  bool? get isLowerBound => _$this._isLowerBound;
  set isLowerBound(bool? isLowerBound) => _$this._isLowerBound = isLowerBound;

  HalfLifeBuilder() {
    HalfLife._defaults(this);
  }

  HalfLifeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _hours = $v.hours;
      _isLowerBound = $v.isLowerBound;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HalfLife other) {
    _$v = other as _$HalfLife;
  }

  @override
  void update(void Function(HalfLifeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HalfLife build() => _build();

  _$HalfLife _build() {
    final _$result = _$v ??
        _$HalfLife._(
          hours: hours,
          isLowerBound: isLowerBound,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
