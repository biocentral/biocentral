// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'protein_analysis_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProteinAnalysisResult extends ProteinAnalysisResult {
  @override
  final String seqId;
  @override
  final String sequence;
  @override
  final PerplexityResult perplexity;
  @override
  final ProtParamResult protparam;
  @override
  final UniProtResult uniprot;
  @override
  final PerResidueClassOutput conservation;
  @override
  final SecondaryStructureResult secondaryStructure;
  @override
  final BindingResult binding;
  @override
  final PerResidueValueOutput disorderSeth;
  @override
  final PerResidueValueOutput disorderUdonpred;
  @override
  final PerResidueClassOutput membraneTmbed;
  @override
  final PerSequenceClassOutput membraneLightAttention;
  @override
  final PerSequenceClassOutput subcellularLocalization;
  @override
  final PerSequenceClassOutput exotoxin;

  factory _$ProteinAnalysisResult(
          [void Function(ProteinAnalysisResultBuilder)? updates]) =>
      (ProteinAnalysisResultBuilder()..update(updates))._build();

  _$ProteinAnalysisResult._(
      {required this.seqId,
      required this.sequence,
      required this.perplexity,
      required this.protparam,
      required this.uniprot,
      required this.conservation,
      required this.secondaryStructure,
      required this.binding,
      required this.disorderSeth,
      required this.disorderUdonpred,
      required this.membraneTmbed,
      required this.membraneLightAttention,
      required this.subcellularLocalization,
      required this.exotoxin})
      : super._();
  @override
  ProteinAnalysisResult rebuild(
          void Function(ProteinAnalysisResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProteinAnalysisResultBuilder toBuilder() =>
      ProteinAnalysisResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProteinAnalysisResult &&
        seqId == other.seqId &&
        sequence == other.sequence &&
        perplexity == other.perplexity &&
        protparam == other.protparam &&
        uniprot == other.uniprot &&
        conservation == other.conservation &&
        secondaryStructure == other.secondaryStructure &&
        binding == other.binding &&
        disorderSeth == other.disorderSeth &&
        disorderUdonpred == other.disorderUdonpred &&
        membraneTmbed == other.membraneTmbed &&
        membraneLightAttention == other.membraneLightAttention &&
        subcellularLocalization == other.subcellularLocalization &&
        exotoxin == other.exotoxin;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, seqId.hashCode);
    _$hash = $jc(_$hash, sequence.hashCode);
    _$hash = $jc(_$hash, perplexity.hashCode);
    _$hash = $jc(_$hash, protparam.hashCode);
    _$hash = $jc(_$hash, uniprot.hashCode);
    _$hash = $jc(_$hash, conservation.hashCode);
    _$hash = $jc(_$hash, secondaryStructure.hashCode);
    _$hash = $jc(_$hash, binding.hashCode);
    _$hash = $jc(_$hash, disorderSeth.hashCode);
    _$hash = $jc(_$hash, disorderUdonpred.hashCode);
    _$hash = $jc(_$hash, membraneTmbed.hashCode);
    _$hash = $jc(_$hash, membraneLightAttention.hashCode);
    _$hash = $jc(_$hash, subcellularLocalization.hashCode);
    _$hash = $jc(_$hash, exotoxin.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProteinAnalysisResult')
          ..add('seqId', seqId)
          ..add('sequence', sequence)
          ..add('perplexity', perplexity)
          ..add('protparam', protparam)
          ..add('uniprot', uniprot)
          ..add('conservation', conservation)
          ..add('secondaryStructure', secondaryStructure)
          ..add('binding', binding)
          ..add('disorderSeth', disorderSeth)
          ..add('disorderUdonpred', disorderUdonpred)
          ..add('membraneTmbed', membraneTmbed)
          ..add('membraneLightAttention', membraneLightAttention)
          ..add('subcellularLocalization', subcellularLocalization)
          ..add('exotoxin', exotoxin))
        .toString();
  }
}

class ProteinAnalysisResultBuilder
    implements Builder<ProteinAnalysisResult, ProteinAnalysisResultBuilder> {
  _$ProteinAnalysisResult? _$v;

  String? _seqId;
  String? get seqId => _$this._seqId;
  set seqId(String? seqId) => _$this._seqId = seqId;

  String? _sequence;
  String? get sequence => _$this._sequence;
  set sequence(String? sequence) => _$this._sequence = sequence;

  PerplexityResultBuilder? _perplexity;
  PerplexityResultBuilder get perplexity =>
      _$this._perplexity ??= PerplexityResultBuilder();
  set perplexity(PerplexityResultBuilder? perplexity) =>
      _$this._perplexity = perplexity;

  ProtParamResultBuilder? _protparam;
  ProtParamResultBuilder get protparam =>
      _$this._protparam ??= ProtParamResultBuilder();
  set protparam(ProtParamResultBuilder? protparam) =>
      _$this._protparam = protparam;

  UniProtResultBuilder? _uniprot;
  UniProtResultBuilder get uniprot =>
      _$this._uniprot ??= UniProtResultBuilder();
  set uniprot(UniProtResultBuilder? uniprot) => _$this._uniprot = uniprot;

  PerResidueClassOutputBuilder? _conservation;
  PerResidueClassOutputBuilder get conservation =>
      _$this._conservation ??= PerResidueClassOutputBuilder();
  set conservation(PerResidueClassOutputBuilder? conservation) =>
      _$this._conservation = conservation;

  SecondaryStructureResultBuilder? _secondaryStructure;
  SecondaryStructureResultBuilder get secondaryStructure =>
      _$this._secondaryStructure ??= SecondaryStructureResultBuilder();
  set secondaryStructure(SecondaryStructureResultBuilder? secondaryStructure) =>
      _$this._secondaryStructure = secondaryStructure;

  BindingResultBuilder? _binding;
  BindingResultBuilder get binding =>
      _$this._binding ??= BindingResultBuilder();
  set binding(BindingResultBuilder? binding) => _$this._binding = binding;

  PerResidueValueOutputBuilder? _disorderSeth;
  PerResidueValueOutputBuilder get disorderSeth =>
      _$this._disorderSeth ??= PerResidueValueOutputBuilder();
  set disorderSeth(PerResidueValueOutputBuilder? disorderSeth) =>
      _$this._disorderSeth = disorderSeth;

  PerResidueValueOutputBuilder? _disorderUdonpred;
  PerResidueValueOutputBuilder get disorderUdonpred =>
      _$this._disorderUdonpred ??= PerResidueValueOutputBuilder();
  set disorderUdonpred(PerResidueValueOutputBuilder? disorderUdonpred) =>
      _$this._disorderUdonpred = disorderUdonpred;

  PerResidueClassOutputBuilder? _membraneTmbed;
  PerResidueClassOutputBuilder get membraneTmbed =>
      _$this._membraneTmbed ??= PerResidueClassOutputBuilder();
  set membraneTmbed(PerResidueClassOutputBuilder? membraneTmbed) =>
      _$this._membraneTmbed = membraneTmbed;

  PerSequenceClassOutputBuilder? _membraneLightAttention;
  PerSequenceClassOutputBuilder get membraneLightAttention =>
      _$this._membraneLightAttention ??= PerSequenceClassOutputBuilder();
  set membraneLightAttention(
          PerSequenceClassOutputBuilder? membraneLightAttention) =>
      _$this._membraneLightAttention = membraneLightAttention;

  PerSequenceClassOutputBuilder? _subcellularLocalization;
  PerSequenceClassOutputBuilder get subcellularLocalization =>
      _$this._subcellularLocalization ??= PerSequenceClassOutputBuilder();
  set subcellularLocalization(
          PerSequenceClassOutputBuilder? subcellularLocalization) =>
      _$this._subcellularLocalization = subcellularLocalization;

  PerSequenceClassOutputBuilder? _exotoxin;
  PerSequenceClassOutputBuilder get exotoxin =>
      _$this._exotoxin ??= PerSequenceClassOutputBuilder();
  set exotoxin(PerSequenceClassOutputBuilder? exotoxin) =>
      _$this._exotoxin = exotoxin;

  ProteinAnalysisResultBuilder() {
    ProteinAnalysisResult._defaults(this);
  }

  ProteinAnalysisResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _seqId = $v.seqId;
      _sequence = $v.sequence;
      _perplexity = $v.perplexity.toBuilder();
      _protparam = $v.protparam.toBuilder();
      _uniprot = $v.uniprot.toBuilder();
      _conservation = $v.conservation.toBuilder();
      _secondaryStructure = $v.secondaryStructure.toBuilder();
      _binding = $v.binding.toBuilder();
      _disorderSeth = $v.disorderSeth.toBuilder();
      _disorderUdonpred = $v.disorderUdonpred.toBuilder();
      _membraneTmbed = $v.membraneTmbed.toBuilder();
      _membraneLightAttention = $v.membraneLightAttention.toBuilder();
      _subcellularLocalization = $v.subcellularLocalization.toBuilder();
      _exotoxin = $v.exotoxin.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProteinAnalysisResult other) {
    _$v = other as _$ProteinAnalysisResult;
  }

  @override
  void update(void Function(ProteinAnalysisResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProteinAnalysisResult build() => _build();

  _$ProteinAnalysisResult _build() {
    _$ProteinAnalysisResult _$result;
    try {
      _$result = _$v ??
          _$ProteinAnalysisResult._(
            seqId: BuiltValueNullFieldError.checkNotNull(
                seqId, r'ProteinAnalysisResult', 'seqId'),
            sequence: BuiltValueNullFieldError.checkNotNull(
                sequence, r'ProteinAnalysisResult', 'sequence'),
            perplexity: perplexity.build(),
            protparam: protparam.build(),
            uniprot: uniprot.build(),
            conservation: conservation.build(),
            secondaryStructure: secondaryStructure.build(),
            binding: binding.build(),
            disorderSeth: disorderSeth.build(),
            disorderUdonpred: disorderUdonpred.build(),
            membraneTmbed: membraneTmbed.build(),
            membraneLightAttention: membraneLightAttention.build(),
            subcellularLocalization: subcellularLocalization.build(),
            exotoxin: exotoxin.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'perplexity';
        perplexity.build();
        _$failedField = 'protparam';
        protparam.build();
        _$failedField = 'uniprot';
        uniprot.build();
        _$failedField = 'conservation';
        conservation.build();
        _$failedField = 'secondaryStructure';
        secondaryStructure.build();
        _$failedField = 'binding';
        binding.build();
        _$failedField = 'disorderSeth';
        disorderSeth.build();
        _$failedField = 'disorderUdonpred';
        disorderUdonpred.build();
        _$failedField = 'membraneTmbed';
        membraneTmbed.build();
        _$failedField = 'membraneLightAttention';
        membraneLightAttention.build();
        _$failedField = 'subcellularLocalization';
        subcellularLocalization.build();
        _$failedField = 'exotoxin';
        exotoxin.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProteinAnalysisResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
