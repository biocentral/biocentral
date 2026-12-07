// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'secondary_structure_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SecondaryStructureResult extends SecondaryStructureResult {
  @override
  final PerResidueClassOutput d3;
  @override
  final PerResidueClassOutput d8;

  factory _$SecondaryStructureResult(
          [void Function(SecondaryStructureResultBuilder)? updates]) =>
      (SecondaryStructureResultBuilder()..update(updates))._build();

  _$SecondaryStructureResult._({required this.d3, required this.d8})
      : super._();
  @override
  SecondaryStructureResult rebuild(
          void Function(SecondaryStructureResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SecondaryStructureResultBuilder toBuilder() =>
      SecondaryStructureResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SecondaryStructureResult &&
        d3 == other.d3 &&
        d8 == other.d8;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, d3.hashCode);
    _$hash = $jc(_$hash, d8.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SecondaryStructureResult')
          ..add('d3', d3)
          ..add('d8', d8))
        .toString();
  }
}

class SecondaryStructureResultBuilder
    implements
        Builder<SecondaryStructureResult, SecondaryStructureResultBuilder> {
  _$SecondaryStructureResult? _$v;

  PerResidueClassOutputBuilder? _d3;
  PerResidueClassOutputBuilder get d3 =>
      _$this._d3 ??= PerResidueClassOutputBuilder();
  set d3(PerResidueClassOutputBuilder? d3) => _$this._d3 = d3;

  PerResidueClassOutputBuilder? _d8;
  PerResidueClassOutputBuilder get d8 =>
      _$this._d8 ??= PerResidueClassOutputBuilder();
  set d8(PerResidueClassOutputBuilder? d8) => _$this._d8 = d8;

  SecondaryStructureResultBuilder() {
    SecondaryStructureResult._defaults(this);
  }

  SecondaryStructureResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _d3 = $v.d3.toBuilder();
      _d8 = $v.d8.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SecondaryStructureResult other) {
    _$v = other as _$SecondaryStructureResult;
  }

  @override
  void update(void Function(SecondaryStructureResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SecondaryStructureResult build() => _build();

  _$SecondaryStructureResult _build() {
    _$SecondaryStructureResult _$result;
    try {
      _$result = _$v ??
          _$SecondaryStructureResult._(
            d3: d3.build(),
            d8: d8.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'd3';
        d3.build();
        _$failedField = 'd8';
        d8.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SecondaryStructureResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
