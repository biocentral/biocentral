// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prot_param_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProtParamResult extends ProtParamResult {
  @override
  final int length;
  @override
  final int nAnalyzed;
  @override
  final BuiltMap<String, ResidueComposition> composition;
  @override
  final num molecularWeight;
  @override
  final num theoreticalPi;
  @override
  final int nNegative;
  @override
  final int nPositive;
  @override
  final BuiltMap<String, int> atomicComposition;
  @override
  final String formula;
  @override
  final int nAtoms;
  @override
  final ExtinctionCoefficient extinctionCystines;
  @override
  final ExtinctionCoefficient extinctionReduced;
  @override
  final String nTerminalResidue;
  @override
  final HalfLife halfLifeMammalian;
  @override
  final HalfLife halfLifeYeast;
  @override
  final HalfLife halfLifeEColi;
  @override
  final num instabilityIndex;
  @override
  final bool isStable;
  @override
  final num aliphaticIndex;
  @override
  final num gravy;

  factory _$ProtParamResult([void Function(ProtParamResultBuilder)? updates]) =>
      (ProtParamResultBuilder()..update(updates))._build();

  _$ProtParamResult._(
      {required this.length,
      required this.nAnalyzed,
      required this.composition,
      required this.molecularWeight,
      required this.theoreticalPi,
      required this.nNegative,
      required this.nPositive,
      required this.atomicComposition,
      required this.formula,
      required this.nAtoms,
      required this.extinctionCystines,
      required this.extinctionReduced,
      required this.nTerminalResidue,
      required this.halfLifeMammalian,
      required this.halfLifeYeast,
      required this.halfLifeEColi,
      required this.instabilityIndex,
      required this.isStable,
      required this.aliphaticIndex,
      required this.gravy})
      : super._();
  @override
  ProtParamResult rebuild(void Function(ProtParamResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProtParamResultBuilder toBuilder() => ProtParamResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProtParamResult &&
        length == other.length &&
        nAnalyzed == other.nAnalyzed &&
        composition == other.composition &&
        molecularWeight == other.molecularWeight &&
        theoreticalPi == other.theoreticalPi &&
        nNegative == other.nNegative &&
        nPositive == other.nPositive &&
        atomicComposition == other.atomicComposition &&
        formula == other.formula &&
        nAtoms == other.nAtoms &&
        extinctionCystines == other.extinctionCystines &&
        extinctionReduced == other.extinctionReduced &&
        nTerminalResidue == other.nTerminalResidue &&
        halfLifeMammalian == other.halfLifeMammalian &&
        halfLifeYeast == other.halfLifeYeast &&
        halfLifeEColi == other.halfLifeEColi &&
        instabilityIndex == other.instabilityIndex &&
        isStable == other.isStable &&
        aliphaticIndex == other.aliphaticIndex &&
        gravy == other.gravy;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, length.hashCode);
    _$hash = $jc(_$hash, nAnalyzed.hashCode);
    _$hash = $jc(_$hash, composition.hashCode);
    _$hash = $jc(_$hash, molecularWeight.hashCode);
    _$hash = $jc(_$hash, theoreticalPi.hashCode);
    _$hash = $jc(_$hash, nNegative.hashCode);
    _$hash = $jc(_$hash, nPositive.hashCode);
    _$hash = $jc(_$hash, atomicComposition.hashCode);
    _$hash = $jc(_$hash, formula.hashCode);
    _$hash = $jc(_$hash, nAtoms.hashCode);
    _$hash = $jc(_$hash, extinctionCystines.hashCode);
    _$hash = $jc(_$hash, extinctionReduced.hashCode);
    _$hash = $jc(_$hash, nTerminalResidue.hashCode);
    _$hash = $jc(_$hash, halfLifeMammalian.hashCode);
    _$hash = $jc(_$hash, halfLifeYeast.hashCode);
    _$hash = $jc(_$hash, halfLifeEColi.hashCode);
    _$hash = $jc(_$hash, instabilityIndex.hashCode);
    _$hash = $jc(_$hash, isStable.hashCode);
    _$hash = $jc(_$hash, aliphaticIndex.hashCode);
    _$hash = $jc(_$hash, gravy.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProtParamResult')
          ..add('length', length)
          ..add('nAnalyzed', nAnalyzed)
          ..add('composition', composition)
          ..add('molecularWeight', molecularWeight)
          ..add('theoreticalPi', theoreticalPi)
          ..add('nNegative', nNegative)
          ..add('nPositive', nPositive)
          ..add('atomicComposition', atomicComposition)
          ..add('formula', formula)
          ..add('nAtoms', nAtoms)
          ..add('extinctionCystines', extinctionCystines)
          ..add('extinctionReduced', extinctionReduced)
          ..add('nTerminalResidue', nTerminalResidue)
          ..add('halfLifeMammalian', halfLifeMammalian)
          ..add('halfLifeYeast', halfLifeYeast)
          ..add('halfLifeEColi', halfLifeEColi)
          ..add('instabilityIndex', instabilityIndex)
          ..add('isStable', isStable)
          ..add('aliphaticIndex', aliphaticIndex)
          ..add('gravy', gravy))
        .toString();
  }
}

class ProtParamResultBuilder
    implements Builder<ProtParamResult, ProtParamResultBuilder> {
  _$ProtParamResult? _$v;

  int? _length;
  int? get length => _$this._length;
  set length(int? length) => _$this._length = length;

  int? _nAnalyzed;
  int? get nAnalyzed => _$this._nAnalyzed;
  set nAnalyzed(int? nAnalyzed) => _$this._nAnalyzed = nAnalyzed;

  MapBuilder<String, ResidueComposition>? _composition;
  MapBuilder<String, ResidueComposition> get composition =>
      _$this._composition ??= MapBuilder<String, ResidueComposition>();
  set composition(MapBuilder<String, ResidueComposition>? composition) =>
      _$this._composition = composition;

  num? _molecularWeight;
  num? get molecularWeight => _$this._molecularWeight;
  set molecularWeight(num? molecularWeight) =>
      _$this._molecularWeight = molecularWeight;

  num? _theoreticalPi;
  num? get theoreticalPi => _$this._theoreticalPi;
  set theoreticalPi(num? theoreticalPi) =>
      _$this._theoreticalPi = theoreticalPi;

  int? _nNegative;
  int? get nNegative => _$this._nNegative;
  set nNegative(int? nNegative) => _$this._nNegative = nNegative;

  int? _nPositive;
  int? get nPositive => _$this._nPositive;
  set nPositive(int? nPositive) => _$this._nPositive = nPositive;

  MapBuilder<String, int>? _atomicComposition;
  MapBuilder<String, int> get atomicComposition =>
      _$this._atomicComposition ??= MapBuilder<String, int>();
  set atomicComposition(MapBuilder<String, int>? atomicComposition) =>
      _$this._atomicComposition = atomicComposition;

  String? _formula;
  String? get formula => _$this._formula;
  set formula(String? formula) => _$this._formula = formula;

  int? _nAtoms;
  int? get nAtoms => _$this._nAtoms;
  set nAtoms(int? nAtoms) => _$this._nAtoms = nAtoms;

  ExtinctionCoefficientBuilder? _extinctionCystines;
  ExtinctionCoefficientBuilder get extinctionCystines =>
      _$this._extinctionCystines ??= ExtinctionCoefficientBuilder();
  set extinctionCystines(ExtinctionCoefficientBuilder? extinctionCystines) =>
      _$this._extinctionCystines = extinctionCystines;

  ExtinctionCoefficientBuilder? _extinctionReduced;
  ExtinctionCoefficientBuilder get extinctionReduced =>
      _$this._extinctionReduced ??= ExtinctionCoefficientBuilder();
  set extinctionReduced(ExtinctionCoefficientBuilder? extinctionReduced) =>
      _$this._extinctionReduced = extinctionReduced;

  String? _nTerminalResidue;
  String? get nTerminalResidue => _$this._nTerminalResidue;
  set nTerminalResidue(String? nTerminalResidue) =>
      _$this._nTerminalResidue = nTerminalResidue;

  HalfLifeBuilder? _halfLifeMammalian;
  HalfLifeBuilder get halfLifeMammalian =>
      _$this._halfLifeMammalian ??= HalfLifeBuilder();
  set halfLifeMammalian(HalfLifeBuilder? halfLifeMammalian) =>
      _$this._halfLifeMammalian = halfLifeMammalian;

  HalfLifeBuilder? _halfLifeYeast;
  HalfLifeBuilder get halfLifeYeast =>
      _$this._halfLifeYeast ??= HalfLifeBuilder();
  set halfLifeYeast(HalfLifeBuilder? halfLifeYeast) =>
      _$this._halfLifeYeast = halfLifeYeast;

  HalfLifeBuilder? _halfLifeEColi;
  HalfLifeBuilder get halfLifeEColi =>
      _$this._halfLifeEColi ??= HalfLifeBuilder();
  set halfLifeEColi(HalfLifeBuilder? halfLifeEColi) =>
      _$this._halfLifeEColi = halfLifeEColi;

  num? _instabilityIndex;
  num? get instabilityIndex => _$this._instabilityIndex;
  set instabilityIndex(num? instabilityIndex) =>
      _$this._instabilityIndex = instabilityIndex;

  bool? _isStable;
  bool? get isStable => _$this._isStable;
  set isStable(bool? isStable) => _$this._isStable = isStable;

  num? _aliphaticIndex;
  num? get aliphaticIndex => _$this._aliphaticIndex;
  set aliphaticIndex(num? aliphaticIndex) =>
      _$this._aliphaticIndex = aliphaticIndex;

  num? _gravy;
  num? get gravy => _$this._gravy;
  set gravy(num? gravy) => _$this._gravy = gravy;

  ProtParamResultBuilder() {
    ProtParamResult._defaults(this);
  }

  ProtParamResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _length = $v.length;
      _nAnalyzed = $v.nAnalyzed;
      _composition = $v.composition.toBuilder();
      _molecularWeight = $v.molecularWeight;
      _theoreticalPi = $v.theoreticalPi;
      _nNegative = $v.nNegative;
      _nPositive = $v.nPositive;
      _atomicComposition = $v.atomicComposition.toBuilder();
      _formula = $v.formula;
      _nAtoms = $v.nAtoms;
      _extinctionCystines = $v.extinctionCystines.toBuilder();
      _extinctionReduced = $v.extinctionReduced.toBuilder();
      _nTerminalResidue = $v.nTerminalResidue;
      _halfLifeMammalian = $v.halfLifeMammalian.toBuilder();
      _halfLifeYeast = $v.halfLifeYeast.toBuilder();
      _halfLifeEColi = $v.halfLifeEColi.toBuilder();
      _instabilityIndex = $v.instabilityIndex;
      _isStable = $v.isStable;
      _aliphaticIndex = $v.aliphaticIndex;
      _gravy = $v.gravy;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProtParamResult other) {
    _$v = other as _$ProtParamResult;
  }

  @override
  void update(void Function(ProtParamResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProtParamResult build() => _build();

  _$ProtParamResult _build() {
    _$ProtParamResult _$result;
    try {
      _$result = _$v ??
          _$ProtParamResult._(
            length: BuiltValueNullFieldError.checkNotNull(
                length, r'ProtParamResult', 'length'),
            nAnalyzed: BuiltValueNullFieldError.checkNotNull(
                nAnalyzed, r'ProtParamResult', 'nAnalyzed'),
            composition: composition.build(),
            molecularWeight: BuiltValueNullFieldError.checkNotNull(
                molecularWeight, r'ProtParamResult', 'molecularWeight'),
            theoreticalPi: BuiltValueNullFieldError.checkNotNull(
                theoreticalPi, r'ProtParamResult', 'theoreticalPi'),
            nNegative: BuiltValueNullFieldError.checkNotNull(
                nNegative, r'ProtParamResult', 'nNegative'),
            nPositive: BuiltValueNullFieldError.checkNotNull(
                nPositive, r'ProtParamResult', 'nPositive'),
            atomicComposition: atomicComposition.build(),
            formula: BuiltValueNullFieldError.checkNotNull(
                formula, r'ProtParamResult', 'formula'),
            nAtoms: BuiltValueNullFieldError.checkNotNull(
                nAtoms, r'ProtParamResult', 'nAtoms'),
            extinctionCystines: extinctionCystines.build(),
            extinctionReduced: extinctionReduced.build(),
            nTerminalResidue: BuiltValueNullFieldError.checkNotNull(
                nTerminalResidue, r'ProtParamResult', 'nTerminalResidue'),
            halfLifeMammalian: halfLifeMammalian.build(),
            halfLifeYeast: halfLifeYeast.build(),
            halfLifeEColi: halfLifeEColi.build(),
            instabilityIndex: BuiltValueNullFieldError.checkNotNull(
                instabilityIndex, r'ProtParamResult', 'instabilityIndex'),
            isStable: BuiltValueNullFieldError.checkNotNull(
                isStable, r'ProtParamResult', 'isStable'),
            aliphaticIndex: BuiltValueNullFieldError.checkNotNull(
                aliphaticIndex, r'ProtParamResult', 'aliphaticIndex'),
            gravy: BuiltValueNullFieldError.checkNotNull(
                gravy, r'ProtParamResult', 'gravy'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'composition';
        composition.build();

        _$failedField = 'atomicComposition';
        atomicComposition.build();

        _$failedField = 'extinctionCystines';
        extinctionCystines.build();
        _$failedField = 'extinctionReduced';
        extinctionReduced.build();

        _$failedField = 'halfLifeMammalian';
        halfLifeMammalian.build();
        _$failedField = 'halfLifeYeast';
        halfLifeYeast.build();
        _$failedField = 'halfLifeEColi';
        halfLifeEColi.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProtParamResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
