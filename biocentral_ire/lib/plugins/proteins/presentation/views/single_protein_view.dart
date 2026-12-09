import 'dart:math' as math;

import 'package:biocentral/plugins/proteins/domain/protein_repository.dart';
import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:biocentral/sdk/presentation/plots/biocentral_bar_plot.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_entity_navigator.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SingleProteinViewMode { visualize, compare }

class SingleProteinView extends StatefulWidget {
  const SingleProteinView({super.key});

  @override
  State<SingleProteinView> createState() => _SingleProteinViewState();
}

class _SingleProteinViewState extends State<SingleProteinView> with AutomaticKeepAliveClientMixin {
  String? _selectedId;
  SingleProteinViewMode _mode = SingleProteinViewMode.visualize;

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
                        onSelected: (id) => setState(() => _selectedId = id),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SegmentedButton<SingleProteinViewMode>(
                    segments: const [
                      ButtonSegment(value: SingleProteinViewMode.visualize, label: Text('Visualize')),
                      // Compare mode (prediction vs. ground truth) is not implemented yet
                      ButtonSegment(value: SingleProteinViewMode.compare, label: Text('Compare'), enabled: false),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                ],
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
    return SingleChildScrollView(child: ProteinVisualization(protein: protein));
  }

  @override
  bool get wantKeepAlive => true;
}


class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final String? tooltip;

  const _InfoCard({required this.label, required this.value, this.sub, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            Text(value, style: theme.textTheme.titleMedium),
            if (sub != null) Text(sub!, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
    return tooltip == null ? card : Tooltip(message: tooltip!, child: card);
  }
}

/// Normal visualization mode: all protein attributes and analysis results
class ProteinVisualization extends StatelessWidget {
  final BiocentralProtein protein;

  const ProteinVisualization({required this.protein, super.key});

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
        else ...[
          Text('Per-sequence features (predicted)', style: theme.textTheme.titleMedium),
          _buildSummaryCards(context),
          const Divider(),
          const SizedBox(height: 8),
          // Key by id, so that the viewer state (zoom, visibility) is reset for another protein
          ResidueTrackViewer(key: ValueKey(protein.id), protein: protein),
          const Divider(),
          const SizedBox(height: 8),
          _buildProtParam(context),
        ],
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
          _InfoCard(label: meta.name, value: value, sub: meta.description, tooltip: meta.description),
        if (ppl != null)
          _InfoCard(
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
    return _InfoCard(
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
      _InfoCard(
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
            for (final c in cards) _InfoCard(label: c.$1, value: c.$2, sub: c.$3, tooltip: _protParamExplanations[c.$1]),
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

/// Legend entry: color, label and explanation
typedef _LegendEntry = (Color, String, String);

/// Zoomable viewer with aligned, collapsible per-residue class and value tracks
class ResidueTrackViewer extends StatefulWidget {
  final BiocentralProtein protein;

  const ResidueTrackViewer({required this.protein, super.key});

  @override
  State<ResidueTrackViewer> createState() => _ResidueTrackViewerState();
}

class _ResidueTrackViewerState extends State<ResidueTrackViewer> {
  static const double _labelWidth = 170;
  static const List<Color> _palette = [
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFF59E0B),
    Color(0xFFDC2626),
    Color(0xFF7C3AED),
    Color(0xFF0D9488),
    Color(0xFFDB2777),
    Color(0xFF64748B),
    Color(0xFF84CC16),
    Color(0xFFEA580C),
  ];

  static const Map<String, (Color, String, String)> _consensusClasses = {
    'D': (Color(0xFFDC2626), 'Both disordered', 'Both predictors call the residue disordered'),
    'O': (Color(0xFFBBF7D0), 'Both ordered', 'Both predictors call the residue ordered'),
    'x': (Color(0xFF181817), 'Disagreement', 'Prediction methods disagree'),
  };

  late RangeValues _window; // 1-based inclusive residue window
  int? _hover; // 1-based
  String? _distributionTrack;
  final Set<String> _hidden = {};

  int get _n => widget.protein.sequence.seq.length;

  double get _max => _n.toDouble().clamp(2, double.infinity);

  @override
  void initState() {
    super.initState();
    _window = RangeValues(1, _max);
  }

  Color _classColor(ClassTrack track, String c) {
    if (track.name == BiocentralProtein.disorderConsensusName) {
      return _consensusClasses[c]?.$1 ?? Colors.grey;
    }
    final classes = track.metadata?.classes?.toList() ?? [];
    final idx = classes.indexWhere((cl) => cl.shortcut == c);
    // "none" classes (e.g. '-') are drawn transparent
    if (c == '-') {
      return Colors.transparent;
    }
    return _palette[(idx < 0 ? c.codeUnitAt(0) : idx) % _palette.length];
  }

  List<_LegendEntry> _legendEntries(ClassTrack t) {
    if (t.name == BiocentralProtein.disorderConsensusName) {
      return _consensusClasses.values.map((e) => (e.$1, e.$2, e.$3)).toList();
    }
    return [
      for (final c in t.metadata?.classes?.toList() ?? <OutputClass>[])
        (_classColor(t, c.shortcut), '${c.shortcut} ${c.label}', c.description),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final classTracks = [...widget.protein.classTracks];
    final consensus = widget.protein.disorderConsensusTrack;
    final valueTracks = widget.protein.valueTracks;
    final start = _window.start.round();
    final end = _window.end.round();
    final span = (end - start + 1).clamp(1, _n);
    final allNames = [
      ...classTracks.map((t) => t.name),
      ...valueTracks.map((t) => t.name),
      if (consensus != null) consensus.name,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Per-residue features (predicted)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final name in allNames)
              FilterChip(
                visualDensity: VisualDensity.compact,
                label: Text(name),
                selected: !_hidden.contains(name),
                onSelected: (_) => _toggle(name),
              ),
            TextButton(onPressed: () => setState(_hidden.clear), child: const Text('Show all')),
            TextButton(onPressed: () => setState(() => _hidden.addAll(allNames)), child: const Text('Hide all')),
          ],
        ),
        const SizedBox(height: 8),
        // Slider is aligned with the plot area of the tracks
        Row(
          children: [
            SizedBox(
              width: _labelWidth,
              child: Text('Residues $start-$end ($span aa)', style: Theme.of(context).textTheme.bodySmall),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  rangeTrackShape: const _FullWidthRangeTrackShape(),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 0),
                  trackHeight: 6,
                ),
                child: RangeSlider(
                  min: 1,
                  max: _max,
                  values: _window,
                  onChanged: (v) => setState(() => _window = RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
                ),
              ),
            ),
            TextButton(onPressed: () => setState(() => _window = RangeValues(1, _max)), child: const Text('Reset')),
          ],
        ),
        Row(
          children: [
            const SizedBox(width: _labelWidth),
            Expanded(
              child: CustomPaint(
                size: const Size.fromHeight(22),
                painter: _RulerPainter(start: start, end: end, color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final plotWidth = (constraints.maxWidth - _labelWidth).clamp(1.0, double.infinity);
            return MouseRegion(
              onHover: (e) {
                final x = e.localPosition.dx - _labelWidth;
                if (x < 0 || x > plotWidth) {
                  setState(() => _hover = null);
                  return;
                }
                setState(() => _hover = (start + (x / plotWidth * span).floor()).clamp(1, _n));
              },
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                // Click zooms to the hovered residue
                onTapUp: (d) {
                  final x = d.localPosition.dx - _labelWidth;
                  if (x < 0 || x > plotWidth) {
                    return;
                  }
                  final r = (start + (x / plotWidth * span).floor()).clamp(1, _n);
                  setState(() => _window = RangeValues(r.toDouble(), r.toDouble()));
                },
                child: Stack(
                children: [
                  Column(
                    children: [
                      for (final t in classTracks)
                        _trackBlock(t.name, t.description, 18, _classPainter(t, start, end), _legendEntries(t)),
                      for (final t in valueTracks)
                        _trackBlock(t.name, t.description, 64, _valuePainter(t, start, end), const [], note: _valueNote(t)),
                      if (consensus != null)
                        _trackBlock(
                          consensus.name,
                          consensus.description,
                          18,
                          _classPainter(consensus, start, end),
                          _legendEntries(consensus),
                        ),
                    ],
                  ),
                  if (_hover != null)
                    Positioned(
                      left: _labelWidth + (_hover! - start + 0.5) / span * plotWidth,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(child: Container(width: 1, color: Colors.black54)),
                    ),
                ],
              ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        if (_hover != null)
          _tooltip(context, _hover!, [...classTracks, if (consensus != null) consensus])
        else
          const Text('Hover over the tracks for residue details, click to zoom to a residue.'),
        const Divider(),
        _distribution(context, [...classTracks, if (consensus != null) consensus], valueTracks),
      ],
    );
  }

  Widget _distribution(BuildContext context, List<ClassTrack> classTracks, List<ValueTrack> valueTracks) {
    final names = [...classTracks.map((t) => t.name), ...valueTracks.map((t) => t.name)];
    if (names.isEmpty) {
      return const SizedBox.shrink();
    }
    final selected = names.contains(_distributionTrack) ? _distributionTrack! : names.first;
    final Map<String, double> data = {};
    final classTrack = classTracks.where((t) => t.name == selected).firstOrNull;
    if (classTrack != null) {
      for (final c in classTrack.values.split('')) {
        data[c] = (data[c] ?? 0) + 1;
      }
    } else {
      final values = valueTracks.firstWhere((t) => t.name == selected).values;
      if (values.isNotEmpty) {
        final lo = values.reduce(math.min);
        final hi = values.reduce(math.max);
        const bins = 20;
        final width = (hi - lo) <= 0 ? 1.0 : (hi - lo) / bins;
        final counts = List<double>.filled(bins, 0);
        for (final v in values) {
          counts[((v - lo) / width).floor().clamp(0, bins - 1)]++;
        }
        for (int i = 0; i < bins; i++) {
          data[(lo + i * width).toStringAsFixed(2)] = counts[i];
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Distribution', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        BiocentralEntityNavigator(
          entityLabel: 'Track',
          entityIds: names,
          selectedId: selected,
          onSelected: (id) => setState(() => _distributionTrack = id),
        ),
        if (data.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 48.0),
            child: SizedBox(
              height: 260,
              child: BiocentralBarPlot(
                data: BiocentralBarPlotData.withoutErrors(data),
                yAxisLabel: 'Residues',
                maxLabelLength: 6,
              ),
            ),
          ),
      ],
    );
  }

  void _toggle(String name) => setState(() {
    if (!_hidden.remove(name)) {
      _hidden.add(name);
    }
  });

  String? _valueNote(ValueTrack t) {
    final meta = t.metadata;
    final parts = <String>[t.description];
    if (meta?.threshold != null) {
      parts.add('Red line: threshold ${meta!.threshold}${meta.higherIs != null ? ' (higher = ${meta.higherIs})' : ''}.');
    }
    return parts.join(' ');
  }

  /// A track with its header (collapse toggle + label), the plot and its legend directly below
  Widget _trackBlock(
    String title,
    String tooltip,
    double height,
    CustomPainter painter,
    List<_LegendEntry> legend, {
    String? note,
  }) {
    final hidden = _hidden.contains(title);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: _labelWidth,
                child: InkWell(
                  onTap: () => _toggle(title),
                  child: Row(
                    children: [
                      Icon(hidden ? Icons.chevron_right : Icons.expand_more, size: 18),
                      Expanded(
                        child: Tooltip(
                          message: tooltip,
                          child: Text(title, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: hidden
                    ? Divider(height: 1, color: Colors.grey.withValues(alpha: 0.4))
                    : CustomPaint(size: Size.fromHeight(height), painter: painter),
              ),
            ],
          ),
          if (!hidden && (legend.isNotEmpty || note != null))
            Padding(
              padding: const EdgeInsets.only(left: _labelWidth, top: 2),
              child: Wrap(
                spacing: 10,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (note != null) Text(note, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  for (final (color, label, description) in legend)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            border: Border.all(color: Colors.grey.withValues(alpha: 0.5), width: 0.5),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Tooltip(
                          message: description,
                          child: Text(label, style: const TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  CustomPainter _classPainter(ClassTrack t, int start, int end) {
    final colors = <String, Color>{};
    for (final c in t.values.split('').toSet()) {
      colors[c] = _classColor(t, c);
    }
    return _ClassTrackPainter(values: t.values, start: start, end: end, colors: colors);
  }

  CustomPainter _valuePainter(ValueTrack t, int start, int end) {
    final range = t.metadata?.valueRange;
    double maxV = t.values.fold<double>(0, (m, v) => v > m ? v : m);
    if (range != null && range.length == 2 && range.last?.isNum == true) {
      maxV = (range.last!.asNum).toDouble();
    }
    return _ValueTrackPainter(
      values: t.values,
      start: start,
      end: end,
      maxValue: maxV <= 0 ? 1 : maxV,
      threshold: t.metadata?.threshold?.toDouble(),
      color: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _tooltip(BuildContext context, int residue, List<ClassTrack> classTracks) {
    final i = residue - 1;
    final chips = <Widget>[
      Chip(
        visualDensity: VisualDensity.compact,
        label: Text('Residue $residue ${widget.protein.sequence.seq[i]}'),
      ),
    ];
    Widget chip(String text, Color? color) => Chip(
      visualDensity: VisualDensity.compact,
      avatar: color == null ? null : CircleAvatar(backgroundColor: color),
      label: Text(text),
    );
    for (final t in classTracks) {
      if (i < t.values.length) {
        final c = t.values[i];
        final String label = t.name == BiocentralProtein.disorderConsensusName
            ? (_consensusClasses[c]?.$2 ?? c)
            : (t.classOf(c)?.label ?? c);
        chips.add(chip('${t.name}: $label', _classColor(t, c)));
      }
    }
    for (final t in widget.protein.valueTracks) {
      if (i < t.values.length) {
        chips.add(chip('${t.name}: ${t.values[i].toStringAsFixed(3)}', null));
      }
    }
    return Wrap(spacing: 6, runSpacing: 4, children: chips);
  }
}

/// Range slider track spanning the full width, so that residue positions line up with the plots
class _FullWidthRangeTrackShape extends RoundedRectRangeSliderTrackShape {
  const _FullWidthRangeTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double height = sliderTheme.trackHeight ?? 4;
    return Rect.fromLTWH(offset.dx, offset.dy + (parentBox.size.height - height) / 2, parentBox.size.width, height);
  }
}

class _RulerPainter extends CustomPainter {
  final int start;
  final int end;
  final Color color;

  _RulerPainter({required this.start, required this.end, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final span = end - start + 1;
    final step = span > 600 ? 100 : (span > 250 ? 50 : (span > 100 ? 25 : (span > 30 ? 10 : 5)));
    final w = size.width / span;
    final paint = Paint()..color = color.withValues(alpha: 0.5);
    for (int t = ((start + step - 1) ~/ step) * step; t <= end; t += step) {
      final x = (t - start + 0.5) * w;
      canvas.drawLine(Offset(x, size.height - 5), Offset(x, size.height), paint);
      final tp = TextPainter(
        text: TextSpan(text: '$t', style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.7))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, size.height - 6 - tp.height));
    }
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) => old.start != start || old.end != end;
}

class _ClassTrackPainter extends CustomPainter {
  final String values;
  final int start;
  final int end;
  final Map<String, Color> colors;

  _ClassTrackPainter({required this.values, required this.start, required this.end, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.grey.withValues(alpha: 0.12));
    final span = end - start + 1;
    final w = size.width / span;
    // Residues are 1-based; values[i - 1] is residue i. A run ends at i if residue i + 1 differs.
    int runStart = start;
    for (int i = start; i <= end && i <= values.length; i++) {
      final isLast = i == end || i == values.length;
      if (isLast || values[i] != values[i - 1]) {
        final color = colors[values[runStart - 1]] ?? Colors.grey;
        canvas.drawRect(
          Rect.fromLTRB((runStart - start) * w, 0, (i - start + 1) * w + 0.5, size.height),
          Paint()..color = color,
        );
        runStart = i + 1;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ClassTrackPainter old) => old.values != values || old.start != start || old.end != end;
}

class _ValueTrackPainter extends CustomPainter {
  final List<double> values;
  final int start;
  final int end;
  final double maxValue;
  final double? threshold;
  final Color color;

  _ValueTrackPainter({
    required this.values,
    required this.start,
    required this.end,
    required this.maxValue,
    required this.threshold,
    required this.color,
  });

  double _y(double v, Size size) => size.height - (v.clamp(0, maxValue) / maxValue) * (size.height - 4) - 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.grey.withValues(alpha: 0.08));
    final span = end - start + 1;
    final w = size.width / span;
    final path = Path();
    bool first = true;
    for (int i = start; i <= end && i <= values.length; i++) {
      final x = (i - start + 0.5) * w;
      final y = _y(values[i - 1], size);
      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    if (threshold != null) {
      final y = _y(threshold!, size);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()..color = Colors.red.withValues(alpha: 0.7));
    }
  }

  @override
  bool shouldRepaint(covariant _ValueTrackPainter old) => old.values != values || old.start != start || old.end != end;
}
