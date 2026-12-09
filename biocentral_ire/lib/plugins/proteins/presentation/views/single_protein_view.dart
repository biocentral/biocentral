import 'package:biocentral/plugins/proteins/domain/protein_repository.dart';
import 'package:biocentral/sdk/model/biocentral_protein.dart';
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
          Text('Per-sequence features (predicted)', style: Theme.of(context).textTheme.titleMedium),
          _buildSummaryCards(context),
          const Divider(),
          const SizedBox(height: 8),
          ResidueTrackViewer(protein: protein),
          const Divider(),
          const SizedBox(height: 8),
          _buildProtParam(context),
        ],
      ],
    );
  }

  Widget _card(BuildContext context, String label, String value, {String? sub}) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            Text(value, style: theme.textTheme.titleMedium),
            if (sub != null) Text(sub, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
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
    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (meta, value) in protein.sequenceClassOutputs)
              _card(context, meta.name, value, sub: meta.description),
            if (ppl != null)
              _card(context, 'Perplexity', ppl.toStringAsFixed(2), sub: protein.analysisResult!.perplexity.method.name),
            for (final track in protein.valueTracks) _valueSummary(context, track),
          ],
        ),
      ],
    );
  }

  /// Fraction of residues called disordered, using the metadata direction and threshold
  Widget _valueSummary(BuildContext context, ValueTrack track) {
    final meta = track.metadata;
    final threshold = meta?.threshold;
    if (meta == null || threshold == null || meta.higherIs == null || track.values.isEmpty) {
      return const SizedBox.shrink();
    }
    final higherIsOrdered = meta.higherIs == 'ordered';
    final count = track.values.where((v) => higherIsOrdered ? v < threshold : v > threshold).length;
    final pct = (100 * count / track.values.length).toStringAsFixed(1);
    return _card(
      context,
      'Disordered (${meta.name})',
      '$pct %',
      sub: 'threshold $threshold, higher = ${meta.higherIs}',
    );
  }

  Widget _buildProtParam(BuildContext context) {
    final p = protein.protParam;
    if (p == null) {
      return const SizedBox.shrink();
    }
    String hl(HalfLife h) => h.hours == null ? 'n/a' : '${h.isLowerBound == true ? '>' : ''}${h.hours} h';
    final rows = <(String, String)>[
      ('Molecular weight', '${p.molecularWeight} Da'),
      ('Theoretical pI', '${p.theoreticalPi}'),
      ('Negative / positive residues', '${p.nNegative} / ${p.nPositive}'),
      ('Formula', '${p.formula} (${p.nAtoms} atoms)'),
      ('Extinction (cystines)', '${p.extinctionCystines.coefficient} (Abs 0.1% ${p.extinctionCystines.abs01Percent})'),
      ('Extinction (reduced)', '${p.extinctionReduced.coefficient} (Abs 0.1% ${p.extinctionReduced.abs01Percent})'),
      ('N-terminal residue', p.nTerminalResidue),
      (
        'Half-life mammalian / yeast / E. coli',
        '${hl(p.halfLifeMammalian)} / ${hl(p.halfLifeYeast)} / ${hl(p.halfLifeEColi)}',
      ),
      ('Instability index', '${p.instabilityIndex} (${p.isStable ? 'stable' : 'unstable'})'),
      ('Aliphatic index', '${p.aliphaticIndex}'),
      ('GRAVY', '${p.gravy}'),
    ];
    final composition = p.composition.entries.where((e) => e.value.count > 0).toList()
      ..sort((a, b) => b.value.count.compareTo(a.value.count));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Physico-chemical properties (ProtParam, calculated)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Table(
          columnWidths: const {0: IntrinsicColumnWidth()},
          children: rows
              .map(
                (r) => TableRow(
                  children: [
                    Padding(padding: const EdgeInsets.only(right: 16, bottom: 2), child: Text(r.$1)),
                    Text(r.$2),
                  ],
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        const Text('Amino acid composition'),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: composition
              .map(
                (e) => Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text('${e.key}: ${e.value.count} (${e.value.percent}%)'),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

/// Zoomable viewer with aligned per-residue class and value tracks
class ResidueTrackViewer extends StatefulWidget {
  final BiocentralProtein protein;

  const ResidueTrackViewer({required this.protein, super.key});

  @override
  State<ResidueTrackViewer> createState() => _ResidueTrackViewerState();
}

class _ResidueTrackViewerState extends State<ResidueTrackViewer> {
  static const double _labelWidth = 150;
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

  late RangeValues _window; // 1-based inclusive residue window
  int? _hover; // 1-based

  int get _n => widget.protein.sequence.seq.length;

  @override
  void initState() {
    super.initState();
    _window = RangeValues(1, _n.toDouble().clamp(2, double.infinity));
  }

  Color _classColor(ClassTrack track, String c) {
    final classes = track.metadata?.classes?.toList() ?? [];
    final idx = classes.indexWhere((cl) => cl.shortcut == c);
    // "none" classes (e.g. '-') are drawn transparent
    if (c == '-') {
      return Colors.transparent;
    }
    return _palette[(idx < 0 ? c.codeUnitAt(0) : idx) % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final classTracks = widget.protein.classTracks;
    final valueTracks = widget.protein.valueTracks;
    final start = _window.start.round();
    final end = _window.end.round();
    final span = (end - start + 1).clamp(1, _n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Per-residue features (predicted)', style: Theme.of(context).textTheme.titleMedium),
        Row(
          children: [
            Text('Residues $start-$end ($span aa)'),
            Expanded(
              child: RangeSlider(
                min: 1,
                max: _n.toDouble().clamp(2, double.infinity),
                values: _window,
                onChanged: (v) => setState(() => _window = RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _window = RangeValues(1, _n.toDouble().clamp(2, double.infinity))),
              child: const Text('Reset'),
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
              onExit: (_) => setState(() => _hover = null),
              child: Stack(
                children: [
                  Column(
                    children: [
                      for (final t in classTracks) _row(t.name, t.description, 18, _classPainter(t, start, end)),
                      for (final t in valueTracks) _row(t.name, t.description, 64, _valuePainter(t, start, end)),
                    ],
                  ),
                  if (_hover != null)
                    Positioned(
                      left: _labelWidth + (_hover! - start + 0.5) / span * plotWidth,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 1, color: Colors.black54),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        if (_hover != null) _tooltip(context, _hover!) else const Text('Hover over the tracks for residue details.'),
        const SizedBox(height: 8),
        for (final t in classTracks) _legend(t),
      ],
    );
  }

  Widget _row(String title, String tooltip, double height, CustomPainter painter) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: _labelWidth,
            child: Tooltip(
              message: tooltip,
              child: Text(title, overflow: TextOverflow.ellipsis),
            ),
          ),
          Expanded(
            child: CustomPaint(size: Size.fromHeight(height), painter: painter),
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

  Widget _tooltip(BuildContext context, int residue) {
    final i = residue - 1;
    final parts = <String>['Residue $residue ${widget.protein.sequence.seq[i]}'];
    for (final t in widget.protein.classTracks) {
      if (i < t.values.length) {
        final c = t.values[i];
        final cl = t.classOf(c);
        parts.add('${t.name}: ${cl != null ? cl.label : c}');
      }
    }
    for (final t in widget.protein.valueTracks) {
      if (i < t.values.length) {
        parts.add('${t.name}: ${t.values[i].toStringAsFixed(3)}');
      }
    }
    return Text(parts.join('   |   '));
  }

  Widget _legend(ClassTrack t) {
    final classes = t.metadata?.classes?.toList() ?? [];
    if (classes.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${t.name}:', style: const TextStyle(fontWeight: FontWeight.bold)),
          for (final c in classes)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 12, height: 12, color: _classColor(t, c.shortcut)),
                const SizedBox(width: 4),
                Tooltip(message: c.description, child: Text('${c.shortcut} ${c.label}')),
              ],
            ),
        ],
      ),
    );
  }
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
    int runStart = start;
    for (int i = start; i <= end && i <= values.length; i++) {
      final isLast = i == end || i == values.length;
      if (isLast || values[i] != values[i - 1]) {
        final runEnd = isLast ? i : i - 1;
        final color = colors[values[runStart - 1]] ?? Colors.grey;
        canvas.drawRect(
          Rect.fromLTRB((runStart - start) * w, 0, (runEnd - start + 1) * w + 0.5, size.height),
          Paint()..color = color,
        );
        runStart = i;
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
