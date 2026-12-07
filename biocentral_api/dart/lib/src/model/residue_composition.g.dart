// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'residue_composition.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ResidueComposition extends ResidueComposition {
  @override
  final int count;
  @override
  final num percent;

  factory _$ResidueComposition(
          [void Function(ResidueCompositionBuilder)? updates]) =>
      (ResidueCompositionBuilder()..update(updates))._build();

  _$ResidueComposition._({required this.count, required this.percent})
      : super._();
  @override
  ResidueComposition rebuild(
          void Function(ResidueCompositionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ResidueCompositionBuilder toBuilder() =>
      ResidueCompositionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ResidueComposition &&
        count == other.count &&
        percent == other.percent;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, count.hashCode);
    _$hash = $jc(_$hash, percent.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ResidueComposition')
          ..add('count', count)
          ..add('percent', percent))
        .toString();
  }
}

class ResidueCompositionBuilder
    implements Builder<ResidueComposition, ResidueCompositionBuilder> {
  _$ResidueComposition? _$v;

  int? _count;
  int? get count => _$this._count;
  set count(int? count) => _$this._count = count;

  num? _percent;
  num? get percent => _$this._percent;
  set percent(num? percent) => _$this._percent = percent;

  ResidueCompositionBuilder() {
    ResidueComposition._defaults(this);
  }

  ResidueCompositionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _count = $v.count;
      _percent = $v.percent;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ResidueComposition other) {
    _$v = other as _$ResidueComposition;
  }

  @override
  void update(void Function(ResidueCompositionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ResidueComposition build() => _build();

  _$ResidueComposition _build() {
    final _$result = _$v ??
        _$ResidueComposition._(
          count: BuiltValueNullFieldError.checkNotNull(
              count, r'ResidueComposition', 'count'),
          percent: BuiltValueNullFieldError.checkNotNull(
              percent, r'ResidueComposition', 'percent'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
