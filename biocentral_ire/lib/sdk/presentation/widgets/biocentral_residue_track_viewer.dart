import 'dart:math' as math;
import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:biocentral/sdk/presentation/plots/biocentral_bar_plot.dart';
import 'package:biocentral/sdk/presentation/plots/biocentral_histogram_kde_plot.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_entity_navigator.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';


/// Legend entry: color, label and explanation
typedef _LegendEntry = (Color, String, String);

/// Zoomable viewer with aligned, collapsible per-residue class and value tracks
class ResidueTrackViewer extends StatefulWidget {
  final BiocentralProtein protein;

  /// Optional externally controlled zoom window (1-based inclusive), e.g. shared with other viewers
  final RangeValues? window;
  final ValueChanged<RangeValues>? onWindowChanged;

  const ResidueTrackViewer({required this.protein, this.window, this.onWindowChanged, super.key});

  @override
  State<ResidueTrackViewer> createState() => _ResidueTrackViewerState();
}

class _ResidueTrackViewerState extends State<ResidueTrackViewer> {
  static const double _labelWidth = 170;
  static const List<Color> _palette = [
    Color(0xFF440154),
    Color(0xFF462775),
    Color(0xFF3D4986),
    Color(0xFF31688D),
    Color(0xFF26838D),
    Color(0xFF209D88),
    Color(0xFF3CB676),
    Color(0xFF70CC56),
    Color(0xFFB5DD35),
    Color(0xFFFDE725),
  ];
  static const List<Color> _smallPalette = [
    Color(0xFF440154),
    Color(0xFF26838D),
    Color(0xFFB5DD35),
    Color(0xFFFDE725),
  ];

  static const Map<String, _LegendEntry> _disorderConsensusClasses = {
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
    _window = widget.window ?? RangeValues(1, _max);
  }

  @override
  void didUpdateWidget(covariant ResidueTrackViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.window != null && widget.window != _window) {
      _window = widget.window!;
    }
  }

  void _setWindow(RangeValues v) {
    setState(() => _window = v);
    widget.onWindowChanged?.call(v);
  }

  Color _classColor(ClassTrack track, String c) {
    if (track.name == BiocentralProtein.disorderConsensusName) {
      return _disorderConsensusClasses[c]?.$1 ?? Colors.grey;
    }
    final classes = track.metadata?.classes?.toList() ?? [];
    final int idx = classes.indexWhere((cl) => cl.shortcut == c);
    // "none" classes (e.g. '-') are drawn transparent
    if (c == '-') {
      return Colors.transparent;
    }
    final palette = track.nClasses <= _smallPalette.length ? _smallPalette : _palette;
    return palette[(idx < 0 ? c.codeUnitAt(0) : idx) % palette.length];
  }

  List<_LegendEntry> _legendEntries(ClassTrack t) {
    if (t.name == BiocentralProtein.disorderConsensusName) {
      return _disorderConsensusClasses.values.map((e) => (e.$1, e.$2, e.$3)).toList();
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
                  onChanged: (v) => _setWindow(RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
                ),
              ),
            ),
            TextButton(onPressed: () => _setWindow(RangeValues(1, _max)), child: const Text('Reset')),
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
                  _setWindow(RangeValues(r.toDouble(), r.toDouble()));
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
    Widget plot = const Text('No data available!');
    if (classTrack != null) {
      for (final c in classTrack.values.split('')) {
        data[c] = (data[c] ?? 0) + 1;
      }
      plot = BiocentralBarPlot(
                data: BiocentralBarPlotData.withoutErrors(data),
                yAxisLabel: 'Residues',
              );
    } else {
      final values = valueTracks.firstWhere((t) => t.name == selected).values;
      plot = BiocentralHistogramKDEPlot(data: values);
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
        Padding(
            padding: const EdgeInsets.only(left: 48.0),
            child: SizedBox(
              height: 260,
              child: plot,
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
            ? (_disorderConsensusClasses[c]?.$2 ?? c)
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