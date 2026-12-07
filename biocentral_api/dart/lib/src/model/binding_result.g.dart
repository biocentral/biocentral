// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'binding_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BindingResult extends BindingResult {
  @override
  final PerResidueClassOutput metal;
  @override
  final PerResidueClassOutput nucleic;
  @override
  final PerResidueClassOutput small;

  factory _$BindingResult([void Function(BindingResultBuilder)? updates]) =>
      (BindingResultBuilder()..update(updates))._build();

  _$BindingResult._(
      {required this.metal, required this.nucleic, required this.small})
      : super._();
  @override
  BindingResult rebuild(void Function(BindingResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BindingResultBuilder toBuilder() => BindingResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BindingResult &&
        metal == other.metal &&
        nucleic == other.nucleic &&
        small == other.small;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, metal.hashCode);
    _$hash = $jc(_$hash, nucleic.hashCode);
    _$hash = $jc(_$hash, small.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BindingResult')
          ..add('metal', metal)
          ..add('nucleic', nucleic)
          ..add('small', small))
        .toString();
  }
}

class BindingResultBuilder
    implements Builder<BindingResult, BindingResultBuilder> {
  _$BindingResult? _$v;

  PerResidueClassOutputBuilder? _metal;
  PerResidueClassOutputBuilder get metal =>
      _$this._metal ??= PerResidueClassOutputBuilder();
  set metal(PerResidueClassOutputBuilder? metal) => _$this._metal = metal;

  PerResidueClassOutputBuilder? _nucleic;
  PerResidueClassOutputBuilder get nucleic =>
      _$this._nucleic ??= PerResidueClassOutputBuilder();
  set nucleic(PerResidueClassOutputBuilder? nucleic) =>
      _$this._nucleic = nucleic;

  PerResidueClassOutputBuilder? _small;
  PerResidueClassOutputBuilder get small =>
      _$this._small ??= PerResidueClassOutputBuilder();
  set small(PerResidueClassOutputBuilder? small) => _$this._small = small;

  BindingResultBuilder() {
    BindingResult._defaults(this);
  }

  BindingResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _metal = $v.metal.toBuilder();
      _nucleic = $v.nucleic.toBuilder();
      _small = $v.small.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BindingResult other) {
    _$v = other as _$BindingResult;
  }

  @override
  void update(void Function(BindingResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BindingResult build() => _build();

  _$BindingResult _build() {
    _$BindingResult _$result;
    try {
      _$result = _$v ??
          _$BindingResult._(
            metal: metal.build(),
            nucleic: nucleic.build(),
            small: small.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'metal';
        metal.build();
        _$failedField = 'nucleic';
        nucleic.build();
        _$failedField = 'small';
        small.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BindingResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
