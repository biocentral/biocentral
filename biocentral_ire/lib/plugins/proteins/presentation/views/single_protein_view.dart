import 'package:biocentral/plugins/proteins/domain/protein_repository.dart';
import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:biocentral/sdk/presentation/plots/biocentral_bar_plot.dart';
import 'package:biocentral/plugins/proteins/presentation/views/protein_compare_view.dart';
import 'package:biocentral/plugins/proteins/presentation/views/uniprot_protein_view.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_entity_navigator.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_info_card.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_residue_track_viewer.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SingleProteinViewMode { visualize, compare }

/// Which result category is shown in visualize mode
enum SingleProteinSection { predictions, protParam, uniprot }

class SingleProteinView extends StatefulWidget {
  const SingleProteinView({super.key});

  @override
  State<SingleProteinView> createState() => _SingleProteinViewState();
}

class _SingleProteinViewState extends State<SingleProteinView> with AutomaticKeepAliveClientMixin {
  String? _selectedId;
  SingleProteinViewMode _mode = SingleProteinViewMode.visualize;
  SingleProteinSection _section = SingleProteinSection.predictions;

  /// Zoom window (1-based inclusive) shared by the prediction and UniProt tracks, null = full sequence
  RangeValues? _window;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ProteinRepository repository = context.read();
    return Builder(
      builder: (context) {
        final ids = repository.databaseToMap().keys.toList();
        if (ids.isNotEmpty && _selectedId == null) {
          _selectedId = ids.first;
        }
        final protein = _selectedId != null ? repository.getEntityById(_selectedId!) : null;
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: BiocentralEntityNavigator(
                        entityLabel: 'Protein',
                        entityIds: ids,
                        selectedId: _selectedId,
                        onSelected: (id) => setState(() {
                          _selectedId = id;
                          _window = null;
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SegmentedButton<SingleProteinViewMode>(
                    segments: const [
                      ButtonSegment(value: SingleProteinViewMode.visualize, label: Text('Visualize')),
                      ButtonSegment(value: SingleProteinViewMode.compare, label: Text('Compare')),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_mode == SingleProteinViewMode.visualize)
              SegmentedButton<SingleProteinSection>(
                segments: const [
                  ButtonSegment(value: SingleProteinSection.predictions, label: Text('Predictions')),
                  ButtonSegment(value: SingleProteinSection.protParam, label: Text('ProtParam')),
                  ButtonSegment(value: SingleProteinSection.uniprot, label: Text('UniProt')),
                ],
                selected: {_section},
                onSelectionChanged: (s) => setState(() => _section = s.first),
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildBody(protein)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BiocentralProtein? protein) {
    if (protein == null) {
      return const Center(child: Text('Select a protein to visualize.'));
    }
    if (_mode == SingleProteinViewMode.compare) {
      return SingleChildScrollView(child: ProteinCompareView(protein: protein));
    }
    return SingleChildScrollView(
      child: ProteinVisualization(
        protein: protein,
        section: _section,
        window: _window,
        onWindowChanged: (w) => setState(() => _window = w),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}


/// Normal visualization mode: all protein attributes and analysis results
class ProteinVisualization extends StatelessWidget {
  final BiocentralProtein protein;
  final SingleProteinSection section;
  final RangeValues? window;
  final ValueChanged<RangeValues> onWindowChanged;

  const ProteinVisualization({
    required this.protein,
    required this.section,
    required this.window,
    required this.onWindowChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(protein.id, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        _buildProteinInfo(context),
        const Divider(),
        const SizedBox(height: 8),
        if (!protein.hasAnalysis)
          const Text('No analysis available. Run the "Analyze proteins" command in the Commands tab.')
        else
          switch (section) {
            SingleProteinSection.predictions => _buildPredictions(context),
            SingleProteinSection.protParam => _buildProtParam(context),
            SingleProteinSection.uniprot => UniProtProteinView(
              key: ValueKey('uniprot-${protein.id}'),
              protein: protein,
              window: _effectiveWindow,
              onWindowChanged: onWindowChanged,
            ),
          },
      ],
    );
  }

  RangeValues get _effectiveWindow =>
      window ?? RangeValues(1, protein.sequence.seq.length.toDouble().clamp(2, double.infinity));

  Widget _buildPredictions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Per-sequence features (predicted)', style: Theme.of(context).textTheme.titleMedium),
        _buildSummaryCards(context),
        const Divider(),
        const SizedBox(height: 8),
        // Key by id, so that the viewer state (visibility) is reset for another protein
        ResidueTrackViewer(
          key: ValueKey(protein.id),
          protein: protein,
          window: _effectiveWindow,
          onWindowChanged: onWindowChanged,
        ),
      ],
    );
  }

  Widget _buildProteinInfo(BuildContext context) {
    final entries = <String, String>{
      'Length': '${protein.sequence.seq.length} aa',
      if (protein.taxonomy.name != null && protein.taxonomy.name!.isNotEmpty) 'Species': protein.taxonomy.name!,
      if (!protein.taxonomy.isUnknown()) 'Taxonomy ID': '${protein.taxonomy.id}',
      if (protein.taxonomy.family != null && protein.taxonomy.family!.isNotEmpty) 'Family': protein.taxonomy.family!,
      ...protein.attributes,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: entries.entries.map((e) => Chip(label: Text('${e.key}: ${e.value}'))).toList(),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final ppl = protein.perplexity;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (meta, value) in protein.sequenceClassOutputs)
          BiocentralInfoCard(label: meta.name, value: value, sub: meta.description, tooltip: meta.description),
        if (ppl != null)
          BiocentralInfoCard(
            label: 'Perplexity',
            value: ppl.toStringAsFixed(2),
            sub: protein.analysisResult!.perplexity.method.name,
            tooltip: 'How well the protein language model predicts this sequence. Lower values mean the sequence is '
                'more "expected" by the model.',
          ),
        for (final track in protein.valueTracks) _valueSummary(track),
        ..._consensusSummary(),
      ],
    );
  }

  /// Fraction of residues called disordered, using the metadata direction and threshold
  Widget _valueSummary(ValueTrack track) {
    final meta = track.metadata;
    final threshold = meta?.threshold;
    if (meta == null || threshold == null || meta.higherIs == null || track.values.isEmpty) {
      return const SizedBox.shrink();
    }
    int count = 0;
    for (int i = 0; i < track.length; i++) {
      if (track.isDisordered(i) == true) {
        count++;
      }
    }
    final pct = (100 * count / track.values.length).toStringAsFixed(1);
    return BiocentralInfoCard(
      label: 'Disordered (${meta.name})',
      value: '$pct %',
      sub: 'threshold $threshold, higher = ${meta.higherIs}',
      tooltip: 'Fraction of residues this predictor calls disordered. ${meta.description}',
    );
  }

  List<Widget> _consensusSummary() {
    final track = protein.disorderConsensusTrack;
    if (track == null || track.values.isEmpty) {
      return [];
    }
    int count(String c) => c.isEmpty ? 0 : track.values.split('').where((x) => x == c).length;
    String pct(int n) => (100 * n / track.values.length).toStringAsFixed(1);
    final both = count('D');
    final none = count('O');
    final agree = both + none;
    return [
      BiocentralInfoCard(
        label: 'Disorder agreement',
        value: '${pct(agree)} %',
        sub: 'both disordered ${pct(both)} %, both ordered ${pct(none)} %',
        tooltip: 'Fraction of residues where both disorder predictors give the same call (ordered or disordered).',
      ),
    ];
  }

  static const Map<String, String> _protParamExplanations = {
    'Molecular weight': 'Sum of the average masses of all residues plus one water molecule, in Dalton.',
    'Theoretical pI': 'pH at which the protein carries no net electrical charge.',
    'Negative residues': 'Number of Asp + Glu residues (negatively charged at neutral pH).',
    'Positive residues': 'Number of Arg + Lys residues (positively charged at neutral pH).',
    'Formula': 'Atomic composition of the protein (elements and counts).',
    'Extinction (cystines)': 'Molar extinction coefficient at 280 nm in water, assuming all Cys pairs form cystines. '
        'Used to estimate protein concentration.',
    'Extinction (reduced)': 'Molar extinction coefficient at 280 nm in water, assuming all Cys residues are reduced.',
    'N-terminal residue': 'First residue of the sequence, which determines the half-life by the N-end rule.',
    'Half-life (mammalian)': 'Estimated time until half of the protein is degraded (N-end rule, mammalian '
        'reticulocytes in vitro). ">" means a lower bound.',
    'Half-life (yeast)': 'Estimated half-life in yeast in vivo (N-end rule). ">" means a lower bound.',
    'Half-life (E. coli)': 'Estimated half-life in E. coli in vivo (N-end rule). ">" means a lower bound.',
    'Instability index': 'Estimate of in vitro stability based on dipeptide composition. '
        'Values above 40 predict an unstable protein.',
    'Aliphatic index': 'Relative volume occupied by aliphatic side chains (Ala, Val, Ile, Leu). '
        'Higher values indicate higher thermostability.',
    'GRAVY': 'Grand average of hydropathicity: mean hydrophobicity of all residues. '
        'Positive values are hydrophobic, negative values are hydrophilic.',
  };

  /// Chemical notation: digits as subscripts (C5220H7993 -> C₅₂₂₀H₇₉₉₃)
  static String _subscriptNumbers(String formula) {
    const subs = '₀₁₂₃₄₅₆₇₈₉';
    return formula.replaceAllMapped(RegExp(r'\d'), (m) => subs[int.parse(m[0]!)]);
  }

  Widget _buildProtParam(BuildContext context) {
    final p = protein.protParam;
    if (p == null) {
      return const SizedBox.shrink();
    }
    String hl(HalfLife h) => h.hours == null ? 'n/a' : '${h.isLowerBound == true ? '>' : ''}${h.hours} h';
    final cards = <(String, String, String?)>[
      ('Molecular weight', '${p.molecularWeight} Da', null),
      ('Theoretical pI', '${p.theoreticalPi}', null),
      ('Negative residues', '${p.nNegative}', null),
      ('Positive residues', '${p.nPositive}', null),
      ('Formula', _subscriptNumbers(p.formula), '${p.nAtoms} atoms'),
      ('Extinction (cystines)', '${p.extinctionCystines.coefficient}', 'Abs 0.1%: ${p.extinctionCystines.abs01Percent}'),
      ('Extinction (reduced)', '${p.extinctionReduced.coefficient}', 'Abs 0.1%: ${p.extinctionReduced.abs01Percent}'),
      ('N-terminal residue', p.nTerminalResidue, null),
      ('Half-life (mammalian)', hl(p.halfLifeMammalian), null),
      ('Half-life (yeast)', hl(p.halfLifeYeast), null),
      ('Half-life (E. coli)', hl(p.halfLifeEColi), null),
      ('Instability index', '${p.instabilityIndex}', p.isStable ? 'stable' : 'unstable'),
      ('Aliphatic index', '${p.aliphaticIndex}', null),
      ('GRAVY', '${p.gravy}', null),
    ];
    final Map<String, double> composition = {
      for (final e in p.composition.entries)
        if (e.value.count > 0) e.key: e.value.percent.toDouble(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Physico-chemical properties (ProtParam, calculated)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in cards) BiocentralInfoCard(label: c.$1, value: c.$2, sub: c.$3, tooltip: _protParamExplanations[c.$1]),
          ],
        ),
        const SizedBox(height: 12),
        Text('Amino acid composition (%)', style: Theme.of(context).textTheme.titleSmall),
        if (composition.isNotEmpty)
          SizedBox(
            height: 260,
            child: BiocentralBarPlot(
              data: BiocentralBarPlotData.withoutErrors(composition),
              yAxisLabel: '%',
              maxLabelLength: 3,
            ),
          ),
      ],
    );
  }
}
