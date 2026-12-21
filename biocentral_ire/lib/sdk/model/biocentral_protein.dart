import 'dart:math' as math;

import 'package:bio_flutter/bio_flutter.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';

/// A per-residue track (class string or numeric values) in a source-independent form,
/// so it can be shown for predictions now and for ground truth data (compare mode) later.
sealed class ResidueTrack {
  final String name;
  final String description;
  final ModelOutputMetaData? metadata;

  const ResidueTrack({required this.name, required this.description, this.metadata});

  int get length;
}

class ClassTrack extends ResidueTrack {
  final String values;

  const ClassTrack({required super.name, required super.description, required this.values, super.metadata});

  @override
  int get length => values.length;

  OutputClass? classOf(String shortcut) {
    for (final c in metadata?.classes ?? <OutputClass>[]) {
      if (c.shortcut == shortcut) {
        return c;
      }
    }
    return null;
  }

  int get nClasses => values.toUpperCase().characters.toSet().length;
}

class ValueTrack extends ResidueTrack {
  final List<double> values;

  const ValueTrack({required super.name, required super.description, required this.values, super.metadata});

  @override
  int get length => values.length;

  /// Whether residue [i] (0-based) is called disordered, based on the metadata threshold and direction.
  /// Null if the metadata does not allow a call.
  bool? isDisordered(int i) {
    final threshold = metadata?.threshold;
    final higherIs = metadata?.higherIs;
    if (threshold == null || higherIs == null || i < 0 || i >= values.length) {
      return null;
    }
    return higherIs == 'ordered' ? values[i] < threshold : values[i] > threshold;
  }
}

/// A protein with an optional server analysis result attached
class BiocentralProtein extends Protein {
  final ProteinAnalysisResult? analysisResult;

  const BiocentralProtein(
    super.id, {
    super.sequence,
    super.embeddings,
    super.taxonomy,
    super.attributes,
    this.analysisResult,
  });

  factory BiocentralProtein.fromProtein(Protein protein, {ProteinAnalysisResult? analysisResult}) {
    return BiocentralProtein(
      protein.id,
      sequence: protein.sequence,
      embeddings: protein.embeddings,
      taxonomy: protein.taxonomy,
      attributes: protein.attributes,
      analysisResult: analysisResult,
    );
  }

  @override
  BiocentralProtein copyWith({id, sequence, embeddings, taxonomy, attributes, analysisResult}) {
    return BiocentralProtein(
      id ?? this.id,
      sequence: sequence ?? this.sequence,
      embeddings: embeddings ?? this.embeddings,
      taxonomy: taxonomy ?? this.taxonomy,
      attributes: attributes ?? this.attributes,
      analysisResult: analysisResult ?? this.analysisResult,
    );
  }

  bool get hasAnalysis => analysisResult != null;

  BiocentralProtein addAnalysisResult(ProteinAnalysisResult result) {
    return BiocentralProtein.fromProtein(this, analysisResult: result);
  }

  static ClassTrack _classTrack(PerResidueClassOutput o) =>
      ClassTrack(name: o.output.name, description: o.output.description, values: o.values, metadata: o.output);

  static ValueTrack _valueTrack(PerResidueValueOutput o) => ValueTrack(
    name: o.output.name,
    description: o.output.description,
    values: o.values.map((v) => v.toDouble()).toList(),
    metadata: o.output,
  );

  /// Per-residue class tracks in display order
  List<ClassTrack> get classTracks {
    final r = analysisResult;
    if (r == null) {
      return [];
    }
    return [
      _classTrack(r.membraneTmbed),
      _classTrack(r.secondaryStructure.d3),
      _classTrack(r.secondaryStructure.d8),
      _classTrack(r.conservation),
      _classTrack(r.binding.metal),
      _classTrack(r.binding.nucleic),
      _classTrack(r.binding.small),
    ];
  }

  /// Per-residue value tracks in display order
  List<ValueTrack> get valueTracks {
    final r = analysisResult;
    if (r == null) {
      return [];
    }
    return [_valueTrack(r.disorderSeth), _valueTrack(r.disorderUdonpred)];
  }

  static const String disorderConsensusName = 'disorder_consensus';

  /// Unified disorder track over both disorder predictors.
  /// D = both disordered, O = both ordered, s = only the first predictor (Seth), u = only the second (UdonPred)
  ClassTrack? get disorderConsensusTrack {
    final tracks = valueTracks;
    if (tracks.length < 2) {
      return null;
    }
    final a = tracks[0];
    final b = tracks[1];
    final buffer = StringBuffer();
    for (int i = 0; i < math.min(a.length, b.length); i++) {
      final da = a.isDisordered(i);
      final db = b.isDisordered(i);
      if (da == null || db == null) {
        return null;
      }
      buffer.write(da && db ? 'D' : (!da && !db ? 'O' : 'x'));
    }
    return ClassTrack(
      name: disorderConsensusName,
      description: 'Agreement of ${a.name} and ${b.name} disorder calls (using each predictor\'s threshold)',
      values: buffer.toString(),
    );
  }

  /// Per-sequence predictions as (output metadata, value)
  List<(ModelOutputMetaData, String)> get sequenceClassOutputs {
    final r = analysisResult;
    if (r == null) {
      return [];
    }
    return [r.membraneLightAttention, r.subcellularLocalization, r.exotoxin].map((o) => (o.output, o.values)).toList();
  }

  ProtParamResult? get protParam => analysisResult?.protparam;

  /// UniProt annotations (ground truth), one entry per matching accession
  UniProtResult? get uniprot => analysisResult?.uniprot;

  static const String observedSecondaryStructureName = 'observed_secondary_structure';

  /// Observed secondary structure derived from the UniProt HELIX, STRAND and TURN features of [entry].
  /// H = helix, E = strand, T = turn, '.' = no observed structure
  ClassTrack observedSecondaryStructure(UniProtEntry entry) {
    final n = sequence.seq.length;
    final chars = List<String>.filled(n, '.');
    const codes = {'HELIX': 'H', 'STRAND': 'E', 'TURN': 'T'};
    for (final f in entry.features ?? <UniProtFeature>[]) {
      final code = codes[f.type];
      if (code == null) {
        continue;
      }
      for (int i = math.max(f.start, 1); i <= math.min(f.end, n); i++) {
        if (chars[i - 1] == '.') {
          chars[i - 1] = code;
        }
      }
    }
    return ClassTrack(
      name: observedSecondaryStructureName,
      description: 'Secondary structure observed in PDB entries (UniProt ${entry.accession})',
      values: chars.join(),
    );
  }

  /// Perplexity of this protein (null if not available)
  num? get perplexity => analysisResult?.perplexity.seq2perplexity.values.firstOrNull;
}

/// Display helpers for the derived variant effect annotation: label, explanation and color.
extension VariantEffectDisplay on VariantEffect {
  String get label => switch (this) {
    VariantEffect.detrimental => 'Detrimental',
    VariantEffect.neutral => 'Neutral',
    VariantEffect.beneficial => 'Beneficial',
    VariantEffect.pathogenic => 'Pathogenic',
    VariantEffect.likelyPathogenic => 'Likely pathogenic',
    VariantEffect.uncertainSignificanceLeftParenthesisVUSRightParenthesis => 'Uncertain significance (VUS)',
    VariantEffect.likelyBenign => 'Likely benign',
    VariantEffect.benign => 'Benign',
    _ => 'Unknown',
  };

  String get description => switch (this) {
    VariantEffect.detrimental =>
      'The variant reduces or abolishes the activity or function of the protein.',
    VariantEffect.neutral => 'The variant has no measurable effect on activity or function (wild-type-like).',
    VariantEffect.beneficial => 'The variant increases or improves the activity or function of the protein.',
    VariantEffect.pathogenic => 'The variant is annotated as disease-causing (pathogenic) in a clinical context.',
    VariantEffect.likelyPathogenic =>
      'The variant is annotated as probably disease-causing in a clinical context.',
    VariantEffect.uncertainSignificanceLeftParenthesisVUSRightParenthesis =>
      'The variant is of uncertain clinical significance; its effect could not be classified.',
    VariantEffect.likelyBenign => 'The variant is annotated as probably not disease-causing in a clinical context.',
    VariantEffect.benign => 'The variant is annotated as not disease-causing in a clinical context.',
    _ => 'The effect of the variant could not be derived from the annotation.',
  };

  /// Functional (experimental) effects: loss, no change or gain of activity.
  bool get isFunctional => this == VariantEffect.detrimental || this == VariantEffect.neutral || this == VariantEffect.beneficial;

  Color get color => switch (this) {
    VariantEffect.detrimental => const Color(0xFFDC2626),
    VariantEffect.neutral => const Color(0xFF6B7280),
    VariantEffect.beneficial => const Color(0xFF16A34A),
    VariantEffect.pathogenic => const Color(0xFF991B1B),
    VariantEffect.likelyPathogenic => const Color(0xFFEA580C),
    VariantEffect.uncertainSignificanceLeftParenthesisVUSRightParenthesis => const Color(0xFFCA8A04),
    VariantEffect.likelyBenign => const Color(0xFF65A30D),
    VariantEffect.benign => const Color(0xFF16A34A),
    _ => const Color(0xFF9CA3AF),
  };
}

/// Display helpers for the derived variant source annotation: label, explanation and color.
extension VariantSourceDisplay on VariantSource {
  String get label => switch (this) {
    VariantSource.experimental => 'Experimental',
    VariantSource.observed => 'Observed',
    VariantSource.predicted => 'Predicted',
    _ => 'Clinical',
  };

  String get description => switch (this) {
    VariantSource.experimental => 'Experimentally introduced mutation (UniProt MUTAGEN feature, e.g. mutagenesis study).',
    VariantSource.observed => 'Naturally observed variant (UniProt VARIANT feature, e.g. population or disease cohort).',
    VariantSource.predicted => 'Predicted by a model or algorithm, not observed experimentally.',
    _ => 'Clinical annotation from a disease variant database.',
  };

  Color get color => switch (this) {
    VariantSource.experimental => const Color(0xFF16A34A),
    VariantSource.observed => const Color(0xFF2563EB),
    VariantSource.predicted => const Color(0xFF9333EA),
    _ => const Color(0xFFDB2777),
  };
}
