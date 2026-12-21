import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:biocentral_api/biocentral_api.dart';

/// Agreement of two annotations over the residues (or items) that could be compared.
/// [total] is the number of residues (or items) that could have been compared, so that
/// [coverage] shows how much of the protein the score is based on.
class Agreement {
  final int agree;
  final int compared;
  final int total;

  const Agreement(this.agree, this.compared, this.total);

  double? get rate => compared == 0 ? null : agree / compared;

  double get coverage => total == 0 ? 0 : compared / total;
}

class Segment {
  final int start; // 1-based inclusive
  final int end;

  const Segment(this.start, this.end);

  @override
  String toString() => '$start-$end';
}

enum CheckStatus { agree, disagree, notAssessable }

/// One sanity check row
class CheckRow {
  final String title;
  final CheckStatus status;
  final String details;

  /// Raw evidence string of the UniProt annotation used (for the ECO badge), if any
  final String? evidence;

  const CheckRow(this.title, this.status, this.details, {this.evidence});
}

class SecondaryStructureComparison {
  final Agreement agreement;

  /// '=' agree, 'x' disagree, '.' skipped (no UniProt annotation)
  final String mismatch;
  final List<String?> evidences;

  const SecondaryStructureComparison(this.agreement, this.mismatch, this.evidences);
}

enum SegmentOutcome { match, shifted, onlyUniProt, onlyPrediction, neither }

class SignalComparison {
  final SegmentOutcome outcome;
  final Segment? predicted;
  final Segment? uniprot;

  /// Null if UniProt has no CHAIN feature
  final bool? chainConsistent;
  final int? chainBoundary;
  final bool? predictedMatchesChain;
  final String? evidence;

  const SignalComparison({
    required this.outcome,
    this.predicted,
    this.uniprot,
    this.chainConsistent,
    this.chainBoundary,
    this.predictedMatchesChain,
    this.evidence,
  });
}

class TransmembraneComparison {
  final List<Segment> uniprot;
  final List<Segment> predicted;
  final int matched;
  final int predictedUnmatched;
  final List<String?> evidences;

  const TransmembraneComparison(this.uniprot, this.predicted, this.matched, this.predictedUnmatched, this.evidences);
}

class BindingRecall {
  final String label;
  final String explanation;
  final Agreement recall;

  const BindingRecall(this.label, this.explanation, this.recall);
}

class BindingComparison {
  final List<BindingRecall> perClass;
  final BindingRecall any;
  final List<String?> evidences;

  const BindingComparison(this.perClass, this.any, this.evidences);
}

/// Contingency table of variant effect annotations vs. conservation predictions (VESPA).
/// Rows are the possible effect labels of one variant category (functional/experimental or clinical),
/// columns are the conservation class labels; cells hold the number of variants with that combination.
class VariantConservationMatrix {
  final String title;
  final List<VariantEffect> rows;
  final List<String> columns;
  final List<List<int>> counts;

  const VariantConservationMatrix(this.title, this.rows, this.columns, this.counts);

  int get total => counts.expand((r) => r).fold(0, (a, b) => a + b);
}

/// Maps ECO evidence codes to one of three reliability badges (empty if no evidence)
String evidenceBadge(String? evidence) {
  if (evidence == null || evidence.isEmpty) {
    return '';
  }
  final codes = RegExp(r'ECO:(\d{7})').allMatches(evidence).map((m) => m.group(1)!).toSet();
  if (codes.contains('0000269')) {
    return 'Experimental';
  }
  if (codes.any(const {'0000250', '0000305', '0000303'}.contains)) {
    return 'Curated / similarity';
  }
  return codes.isEmpty ? '' : 'Automatic';
}

/// Comparison of the analysis predictions with UniProt annotations (reference data, not ground truth).
class ProteinComparison {
  ProteinComparison._();

  static List<UniProtFeature> _features(UniProtEntry e, Set<String> types) =>
      (e.features ?? <UniProtFeature>[]).where((f) => types.contains(f.type)).toList();

  static List<Segment> runs(String s, bool Function(String) test) {
    final result = <Segment>[];
    int? start;
    for (int i = 0; i < s.length; i++) {
      if (test(s[i])) {
        start ??= i + 1;
      } else if (start != null) {
        result.add(Segment(start, i));
        start = null;
      }
    }
    if (start != null) {
      result.add(Segment(start, s.length));
    }
    return result;
  }

  // ------------------------------------------------------------ structure

  /// 3-state prediction vs. observed secondary structure. TURN counts as loop (L).
  /// Residues without a UniProt annotation are skipped, which biases the score towards ordered regions.
  static SecondaryStructureComparison secondaryStructure(BiocentralProtein p, UniProtEntry e) {
    final pred = p.analysisResult!.secondaryStructure.d3.values;
    final obs = p.observedSecondaryStructure(e).values;
    final n = pred.length < obs.length ? pred.length : obs.length;
    final buffer = StringBuffer();
    int agree = 0;
    int compared = 0;
    for (int i = 0; i < n; i++) {
      if (obs[i] == '.') {
        buffer.write('.');
        continue;
      }
      final o = obs[i] == 'T' ? 'L' : obs[i];
      compared++;
      if (o == pred[i]) {
        agree++;
        buffer.write('=');
      } else {
        buffer.write('x');
      }
    }
    return SecondaryStructureComparison(
      Agreement(agree, compared, n),
      buffer.toString(),
      _features(e, {'HELIX', 'STRAND', 'TURN'}).map((f) => f.evidence).toList(),
    );
  }

  static bool _within(Segment a, Segment b, int tol) => (a.start - b.start).abs() <= tol && (a.end - b.end).abs() <= tol;

  static SignalComparison signal(BiocentralProtein p, UniProtEntry e, int tolerance) {
    final tm = p.analysisResult!.membraneTmbed.values;
    final predRuns = runs(tm, (c) => c == 'S');
    final pred = predRuns.isNotEmpty && predRuns.first.start == 1 ? predRuns.first : null;
    final sig = _features(e, {'SIGNAL'}).firstOrNull;
    final uni = sig == null ? null : Segment(sig.start, sig.end);

    final SegmentOutcome outcome;
    if (pred == null && uni == null) {
      outcome = SegmentOutcome.neither;
    } else if (pred == null) {
      outcome = SegmentOutcome.onlyUniProt;
    } else if (uni == null) {
      outcome = SegmentOutcome.onlyPrediction;
    } else {
      outcome = _within(pred, uni, tolerance) ? SegmentOutcome.match : SegmentOutcome.shifted;
    }

    // Chain check: the mature chain (or the propeptide, if present) must start right after the signal peptide
    bool? chainConsistent;
    int? boundary;
    bool? predictedMatchesChain;
    final chain = _features(e, {'CHAIN'}).where((f) => f.start > 1).firstOrNull;
    final propep = _features(e, {'PROPEP'}).where((f) => sig != null && f.start == sig.end + 1).firstOrNull;
    if (sig != null && chain != null) {
      chainConsistent = propep != null ? propep.end == chain.start - 1 : chain.start - 1 == sig.end;
      boundary = propep != null ? propep.start - 1 : chain.start - 1;
      if (pred != null) {
        predictedMatchesChain = (pred.end - boundary).abs() <= tolerance;
      }
    }
    return SignalComparison(
      outcome: outcome,
      predicted: pred,
      uniprot: uni,
      chainConsistent: chainConsistent,
      chainBoundary: boundary,
      predictedMatchesChain: predictedMatchesChain,
      evidence: sig?.evidence,
    );
  }

  static TransmembraneComparison transmembrane(BiocentralProtein p, UniProtEntry e, int tolerance) {
    final tm = p.analysisResult!.membraneTmbed.values;
    final predicted = runs(tm, (c) => 'HhBb'.contains(c));
    final feats = _features(e, {'TRANSMEM'});
    final uniprot = feats.map((f) => Segment(f.start, f.end)).toList();
    final used = <int>{};
    int matched = 0;
    for (final u in uniprot) {
      for (int i = 0; i < predicted.length; i++) {
        if (!used.contains(i) && _within(predicted[i], u, tolerance)) {
          used.add(i);
          matched++;
          break;
        }
      }
    }
    return TransmembraneComparison(uniprot, predicted, matched, predicted.length - used.length, feats.map((f) => f.evidence).toList());
  }

  // ------------------------------------------------------------ function

  static final RegExp _metal = RegExp(
    r'\b(zn|zinc|ca|calcium|mg|magnesium|fe|iron|mn|manganese|cu|copper|co|cobalt|ni|nickel|na|k|metal)\b',
    caseSensitive: false,
  );
  static final RegExp _nucleic = RegExp(r'\b(dna|rna|nucleic)\b', caseSensitive: false);

  /// Recall of BindEmbed predictions on UniProt BINDING and METAL sites.
  /// The ligand class of a site is derived from the feature type and description. Sites without a
  /// known ligand are only used for the "any ligand" recall.
  static BindingComparison binding(BiocentralProtein p, UniProtEntry e) {
    final r = p.analysisResult!.binding;
    final n = p.sequence.seq.length;
    final sites = <String, Set<int>>{'metal': {}, 'nucleic': {}, 'small': {}, 'any': {}};
    final feats = _features(e, {'BINDING', 'METAL'});
    for (final f in feats) {
      final d = f.description ?? '';
      final String? cls = f.type == 'METAL' || _metal.hasMatch(d)
          ? 'metal'
          : (_nucleic.hasMatch(d) ? 'nucleic' : (d.isNotEmpty ? 'small' : null));
      for (int i = f.start; i <= f.end && i <= n; i++) {
        sites['any']!.add(i);
        if (cls != null) {
          sites[cls]!.add(i);
        }
      }
    }
    Agreement recall(Set<int> positions, List<String> strings) {
      int hit = 0;
      for (final pos in positions) {
        if (strings.any((s) => pos <= s.length && s[pos - 1] != '-')) {
          hit++;
        }
      }
      return Agreement(hit, positions.length, positions.length);
    }

    final metal = r.metal.values;
    final nucleic = r.nucleic.values;
    final small = r.small.values;
    return BindingComparison(
      [
        BindingRecall('Metal', 'UniProt METAL sites and BINDING sites with a metal ligand', recall(sites['metal']!, [metal])),
        BindingRecall('Nucleic', 'UniProt BINDING sites with a DNA or RNA ligand', recall(sites['nucleic']!, [nucleic])),
        BindingRecall('Small molecule', 'UniProt BINDING sites with another named ligand', recall(sites['small']!, [small])),
      ],
      BindingRecall(
        'Any ligand',
        'All UniProt BINDING and METAL sites (also those without a ligand name) vs. any BindEmbed class',
        recall(sites['any']!, [metal, nucleic, small]),
      ),
      feats.map((f) => f.evidence).toList(),
    );
  }

  /// Conservation (VESPA) predictions at the annotated variants, as confusion matrices split by variant type.
  ///
  /// Variants with a functional effect (detrimental/neutral/beneficial, typically from mutagenesis experiments)
  /// go into the experimental matrix, variants with a clinical effect (pathogenic/benign/...) into the clinical
  /// matrix; unknown effects are split by their source. Each matrix shows how many variants of an effect are
  /// predicted conserved, average or variable at their position.
  static List<VariantConservationMatrix> variantConservation(BiocentralProtein p, UniProtEntry e) {
    final cons = p.analysisResult!.conservation;
    final classes = cons.output.classes ?? <OutputClass>[];
    final groups = {for (final c in classes) c.shortcut: c.label};
    final columns = <String>[];
    for (final c in classes) {
      if (!columns.contains(c.label)) {
        columns.add(c.label);
      }
    }
    final experimentalRows = [
      VariantEffect.detrimental,
      VariantEffect.neutral,
      VariantEffect.beneficial,
      VariantEffect.unknown,
    ];
    final clinicalRows = [
      VariantEffect.pathogenic,
      VariantEffect.likelyPathogenic,
      VariantEffect.uncertainSignificanceLeftParenthesisVUSRightParenthesis,
      VariantEffect.likelyBenign,
      VariantEffect.benign,
      VariantEffect.unknown,
    ];
    final expCounts = List.generate(experimentalRows.length, (_) => List.filled(columns.length, 0));
    final cliCounts = List.generate(clinicalRows.length, (_) => List.filled(columns.length, 0));
    for (final v in e.variants ?? <AnnotatedVariant>[]) {
      if (v.variant.mutations.isEmpty) {
        continue;
      }
      final position = v.variant.mutations.first.position;
      if (position < 1 || position > cons.values.length) {
        continue;
      }
      final column = columns.indexOf(groups[cons.values[position - 1]] ?? '');
      if (column < 0) {
        continue;
      }
      final effect = v.effectAnnotation.effect;
      final functional = effect.isFunctional ||
          (effect == VariantEffect.unknown && v.sourceAnnotation.source_ == VariantSource.experimental);
      final rows = functional ? experimentalRows : clinicalRows;
      final counts = functional ? expCounts : cliCounts;
      final row = rows.indexOf(effect);
      if (row >= 0) {
        counts[row][column]++;
      }
    }
    final result = <VariantConservationMatrix>[];
    if (expCounts.expand((r) => r).any((c) => c > 0)) {
      result.add(VariantConservationMatrix('Experimental (mutagenesis)', experimentalRows, columns, expCounts));
    }
    if (cliCounts.expand((r) => r).any((c) => c > 0)) {
      result.add(VariantConservationMatrix('Clinical / observed', clinicalRows, columns, cliCounts));
    }
    return result;
  }

  // ------------------------------------------------------------ localization

  static const Map<String, String> _compartmentKeywords = {
    'cell membrane': 'Cell_membrane',
    'plasma membrane': 'Cell_membrane',
    'cytoplasm': 'Cytoplasm',
    'cytosol': 'Cytoplasm',
    'endoplasmic reticulum': 'Endoplasmatic_reticulum',
    'golgi': 'Golgi_apparatus',
    'lysosom': 'Lysosome_or_Vacuole',
    'vacuol': 'Lysosome_or_Vacuole',
    'mitochondri': 'Mitochondrion',
    'nucleus': 'Nucleus',
    'peroxisom': 'Peroxisome',
    'plastid': 'Plastid',
    'chloroplast': 'Plastid',
    'secreted': 'Extracellular',
    'extracellular': 'Extracellular',
  };
  static const Set<String> _secretory = {
    'Extracellular',
    'Endoplasmatic_reticulum',
    'Golgi_apparatus',
    'Lysosome_or_Vacuole',
    'Cell_membrane',
  };

  /// Per-sequence sanity checks between UniProt, TMbed and the LightAttention predictors
  static List<CheckRow> localization(BiocentralProtein p, UniProtEntry e) {
    final r = p.analysisResult!;
    final comments = (e.comments ?? <UniProtComment>[]).where((c) => c.topic == 'SUBCELLULAR LOCATION').toList();
    final locationText = comments.map((c) => c.text).join(' ').toLowerCase();
    final evidence = comments.isEmpty ? null : comments.map((c) => c.text).join(' ');
    final tm = r.membraneTmbed.values;
    final tmbedMembrane = tm.split('').any('HhBb'.contains);
    final tmbedSignal = tm.isNotEmpty && tm[0] == 'S';
    final laMembrane = r.membraneLightAttention.values == 'Membrane';
    final laLocation = r.subcellularLocalization.values;
    final hasTransmem = _features(e, {'TRANSMEM'}).isNotEmpty;
    final rows = <CheckRow>[];

    // Membrane association: UniProt vs. TMbed vs. LightAttention
    if (comments.isEmpty && !hasTransmem) {
      rows.add(const CheckRow('Membrane association', CheckStatus.notAssessable, 'UniProt has no location or TRANSMEM annotation'));
    } else {
      final uniMembrane = locationText.contains('membrane') || hasTransmem;
      final votes = {'UniProt': uniMembrane, 'TMbed': tmbedMembrane, 'LightAttention': laMembrane};
      final agree = votes.values.toSet().length == 1;
      rows.add(
        CheckRow(
          'Membrane association',
          agree ? CheckStatus.agree : CheckStatus.disagree,
          votes.entries.map((v) => '${v.key}: ${v.value ? 'membrane' : 'soluble'}').join(' | '),
          evidence: evidence ?? _features(e, {'TRANSMEM'}).firstOrNull?.evidence,
        ),
      );
    }

    // Compartment: UniProt vs. LightAttention
    final uniCompartments = <String>{
      for (final k in _compartmentKeywords.entries)
        if (locationText.contains(k.key)) k.value,
    };
    if (uniCompartments.isEmpty) {
      rows.add(const CheckRow('Subcellular location', CheckStatus.notAssessable, 'UniProt location could not be mapped to a predictor class'));
    } else {
      rows.add(
        CheckRow(
          'Subcellular location',
          uniCompartments.contains(laLocation) ? CheckStatus.agree : CheckStatus.disagree,
          'UniProt: ${uniCompartments.join(', ')} | LightAttention: $laLocation',
          evidence: evidence,
        ),
      );
    }

    // Secretory signal (TMbed) vs. compartment (LightAttention)
    if (tmbedSignal) {
      rows.add(
        CheckRow(
          'Signal peptide vs. location',
          _secretory.contains(laLocation) ? CheckStatus.agree : CheckStatus.disagree,
          'TMbed predicts a signal peptide; LightAttention: $laLocation',
        ),
      );
    } else {
      rows.add(const CheckRow('Signal peptide vs. location', CheckStatus.notAssessable, 'No signal peptide predicted by TMbed, so no expectation'));
    }
    return rows;
  }
}
