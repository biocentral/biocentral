import 'dart:math' as math;

import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_entity_navigator.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_info_card.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// A feature track definition: title, UniProt feature types and color per type
class _TrackGroup {
  final String title;
  final String description;
  final List<String> types;

  const _TrackGroup(this.title, this.description, this.types);
}

/// Parsed pieces of the raw UniProt protein name string
class _ParsedName {
  final String? recommended;
  final String? ec;
  final List<String> alternatives;

  const _ParsedName(this.recommended, this.ec, this.alternatives);
}

/// A drawable feature (possibly merged) with its lane
class _Placed {
  final String type;
  final int start;
  final int end;
  final int lane;

  const _Placed(this.type, this.start, this.end, this.lane);
}

/// UniProt (ground truth) view of a single protein: identity, per-residue feature tracks,
/// mutation table, annotation text and cross-references.
class UniProtProteinView extends StatefulWidget {
  final BiocentralProtein protein;

  /// Zoom window (1-based inclusive), shared with the prediction viewer
  final RangeValues window;
  final ValueChanged<RangeValues> onWindowChanged;

  const UniProtProteinView({required this.protein, required this.window, required this.onWindowChanged, super.key});

  @override
  State<UniProtProteinView> createState() => _UniProtProteinViewState();
}

class _UniProtProteinViewState extends State<UniProtProteinView> {
  static const double _labelWidth = 170;
  static const double _laneHeight = 14;

  static const List<_TrackGroup> _groups = [
    _TrackGroup('Processing', 'Signal peptide, propeptide and mature chain', ['SIGNAL', 'PROPEP', 'CHAIN']),
    _TrackGroup('Domains and regions', 'Domains, regions, repeats and motifs', [
      'DOMAIN',
      'REGION',
      'REPEAT',
      'MOTIF',
      'COILED',
      'COMPBIAS',
      'ZN_FING',
      'DNA_BIND',
    ]),
    _TrackGroup('Sites', 'Active, binding and other functional sites', ['ACT_SITE', 'BINDING', 'SITE', 'METAL']),
    _TrackGroup('Modifications', 'Disulfide bonds, glycosylation and other modified residues', [
      'DISULFID',
      'CARBOHYD',
      'MOD_RES',
      'LIPID',
      'CROSSLNK',
    ]),
    _TrackGroup('Topology', 'Transmembrane and topological regions', ['TRANSMEM', 'TOPO_DOM', 'INTRAMEM']),
    _TrackGroup('Mutations', 'Mutagenesis experiments and natural variants (click to open the mutation table)', [
      'MUTAGEN',
      'VARIANT',
    ]),
  ];

  static const String _observedTitle = 'Observed secondary structure';
  static const List<String> _mutationTypes = ['MUTAGEN', 'VARIANT'];
  static const Set<String> _hiddenInHover = {'HELIX', 'STRAND', 'TURN'};

  static const Map<String, Color> _typeColors = {
    'SIGNAL': Color(0xFFFDBA74),
    'PROPEP': Color(0xFFFCD34D),
    'CHAIN': Color(0xFFC7D2FE),
    'DOMAIN': Color(0xFF93C5FD),
    'REGION': Color(0xFFA5B4FC),
    'REPEAT': Color(0xFF7DD3FC),
    'MOTIF': Color(0xFFF9A8D4),
    'COILED': Color(0xFFBBF7D0),
    'COMPBIAS': Color(0xFFE5E7EB),
    'ZN_FING': Color(0xFF99F6E4),
    'DNA_BIND': Color(0xFF5EEAD4),
    'ACT_SITE': Color(0xFF111827),
    'BINDING': Color(0xFF2563EB),
    'SITE': Color(0xFF059669),
    'METAL': Color(0xFFDC2626),
    'DISULFID': Color(0xFFEAB308),
    'CARBOHYD': Color(0xFFF97316),
    'MOD_RES': Color(0xFF8B5CF6),
    'LIPID': Color(0xFFA16207),
    'CROSSLNK': Color(0xFFCA8A04),
    'TRANSMEM': Color(0xFFFB7185),
    'TOPO_DOM': Color(0xFFBFDBFE),
    'INTRAMEM': Color(0xFFF472B6),
    'MUTAGEN': Color(0xFFDB2777),
    'VARIANT': Color(0xFF9333EA),
    'HELIX': Color(0xFF16A34A),
    'STRAND': Color(0xFF2563EB),
    'TURN': Color(0xFFF59E0B),
  };

  static const Map<String, Color> _observedColors = {
    'H': Color(0xFF16A34A),
    'E': Color(0xFF2563EB),
    'T': Color(0xFFF59E0B),
  };

  int _entryIndex = 0;
  int? _hover; // 1-based
  int? _selectedMutation; // 1-based residue
  final Set<String> _hidden = {};
  final GlobalKey _mutationTableKey = GlobalKey();

  int get _n => widget.protein.sequence.seq.length;

  UniProtEntry? get _entry {
    final entries = widget.protein.uniprot?.entries.toList() ?? [];
    if (entries.isEmpty) {
      return null;
    }
    return entries[_entryIndex.clamp(0, entries.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.protein.uniprot;
    final entry = _entry;
    if (result == null || entry == null) {
      return const Text('No UniProt data available for this protein.');
    }
    final entries = result.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (entries.length > 1) ...[
          Text('${entries.length} UniProt entries share this sequence', style: Theme.of(context).textTheme.bodyMedium),
          BiocentralEntityNavigator(
            entityLabel: 'UniProt entry',
            entityIds: entries.map((e) => e.accession).toList(),
            selectedId: entry.accession,
            onSelected: (id) => setState(() {
              _entryIndex = entries.indexWhereAccession(id);
              _selectedMutation = null;
            }),
          ),
          const SizedBox(height: 8),
        ],
        _buildHeader(context, result, entry),
        const Divider(),
        _buildTracks(context, entry),
        const Divider(),
        _buildMutationTable(context, entry),
        const Divider(),
        _buildReferences(context, entry),
      ],
    );
  }

  // ---------------------------------------------------------------- header

  static _ParsedName parseName(String? raw) {
    if (raw == null) {
      return const _ParsedName(null, null, []);
    }
    final cleaned = raw.replaceAll(RegExp(r'\s*\{[^}]*\}'), '');
    String? recommended;
    String? ec;
    final alternatives = <String>[];
    for (final part in cleaned.split(';')) {
      final p = part.trim();
      if (p.startsWith('RecName: Full=')) {
        recommended = p.substring('RecName: Full='.length).trim();
      } else if (p.startsWith('AltName: Full=')) {
        alternatives.add(p.substring('AltName: Full='.length).trim());
      } else if (p.startsWith('EC=')) {
        ec ??= p.substring(3).trim();
      }
    }
    recommended ??= cleaned.split(';').first.trim();
    return _ParsedName(recommended, ec, alternatives);
  }

  static String _stripEvidence(String text) =>
      text.replaceAll(RegExp(r'\s*\{ECO:[^}]*\}\.?'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Subcellular locations from the SUBCELLULAR LOCATION comment (evidence tags and notes stripped)
  static List<String> _subcellularLocations(UniProtEntry entry) {
    final result = <String>[];
    for (final c in entry.comments ?? <UniProtComment>[]) {
      if (c.topic != 'SUBCELLULAR LOCATION') {
        continue;
      }
      var text = _stripEvidence(c.text);
      final noteIndex = text.indexOf('Note=');
      if (noteIndex >= 0) {
        text = text.substring(0, noteIndex);
      }
      text = text.replaceFirst(RegExp(r'^SUBCELLULAR LOCATION:\s*'), '');
      for (final part in text.split(RegExp(r'[.;]'))) {
        final p = part.trim();
        if (p.isNotEmpty && !result.contains(p)) {
          result.add(p);
        }
      }
    }
    return result;
  }

  Widget _buildHeader(BuildContext context, UniProtResult result, UniProtEntry entry) {
    final name = parseName(entry.proteinName);
    final gene = entry.geneName == null ? null : entry.geneName!.replaceAll(RegExp(r'\s*\{[^}]*\}'), '');
    final matched = result.matchedBy.name;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name.recommended ?? entry.entryName, style: theme.textTheme.titleLarge),
        if (name.alternatives.isNotEmpty)
          Text('Also known as: ${name.alternatives.join(', ')}', style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            BiocentralInfoCard(
              label: 'Accession',
              value: entry.accession,
              sub: entry.entryName,
              tooltip:
                  'Primary UniProt accession.'
                  '${(entry.secondaryAccessions?.isNotEmpty ?? false) ? ' Secondary: ${entry.secondaryAccessions!.join(', ')}' : ''}',
            ),
            BiocentralInfoCard(
              label: 'Organism',
              value: entry.organism ?? 'unknown',
              sub: entry.taxonomyId != null ? 'Taxonomy ID ${entry.taxonomyId}' : null,
            ),
            if (gene != null && gene.isNotEmpty) BiocentralInfoCard(label: 'Gene', value: gene),
            if (name.ec != null)
              BiocentralInfoCard(label: 'EC number', value: name.ec!, tooltip: 'Enzyme Commission number'),
            BiocentralInfoCard(
              label: 'Matched by',
              value: matched,
              sub: result.release != null ? 'Release ${result.release}' : null,
              tooltip: 'How the sequence was linked to this UniProt entry (accession or sequence hash).',
            ),
            if (entry.sequence != widget.protein.sequence.seq)
              const BiocentralInfoCard(
                label: 'Sequence',
                value: 'differs',
                sub: 'UniProt sequence is not identical',
                tooltip: 'Residue positions of UniProt features may not match the analyzed sequence.',
              ),
          ],
        ),
        if (_subcellularLocations(entry).isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Subcellular location:', style: theme.textTheme.bodyMedium),
              for (final l in _subcellularLocations(entry))
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.place_outlined, size: 14),
                  label: Text(l),
                ),
            ],
          ),
        ],
        Text('Keywords:', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
        if (entry.keywords?.isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [for (final k in entry.keywords!) Chip(visualDensity: VisualDensity.compact, label: Text(k))],
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------- tracks

  List<UniProtFeature> _featuresOf(UniProtEntry entry, List<String> types) => [
    for (final f in entry.features ?? <UniProtFeature>[])
      if (types.contains(f.type)) f,
  ];

  /// Greedy lane packing, so overlapping features do not hide each other
  static List<_Placed> _pack(List<(String, int, int)> items) {
    final sorted = [...items]..sort((a, b) => a.$2.compareTo(b.$2));
    final laneEnds = <int>[];
    final placed = <_Placed>[];
    for (final (type, s, e) in sorted) {
      int lane = laneEnds.indexWhere((end) => end < s);
      if (lane < 0) {
        laneEnds.add(e);
        lane = laneEnds.length - 1;
      } else {
        laneEnds[lane] = e;
      }
      placed.add(_Placed(type, s, e, lane));
    }
    return placed;
  }

  /// Runs of identical observed secondary structure classes
  List<(String, int, int)> _observedRuns(UniProtEntry entry) {
    final values = widget.protein.observedSecondaryStructure(entry).values;
    final runs = <(String, int, int)>[];
    int i = 0;
    while (i < values.length) {
      final c = values[i];
      int j = i;
      while (j + 1 < values.length && values[j + 1] == c) {
        j++;
      }
      if (c != '.') {
        final type = c == 'H' ? 'HELIX' : (c == 'E' ? 'STRAND' : 'TURN');
        runs.add((type, i + 1, j + 1));
      }
      i = j + 1;
    }
    return runs;
  }

  Widget _buildTracks(BuildContext context, UniProtEntry entry) {
    final start = widget.window.start.round();
    final end = widget.window.end.round();
    final span = (end - start + 1).clamp(1, _n);
    final double max = math.max(2, _n).toDouble();

    final blocks = <(String, String, List<_Placed>)>[];
    for (final g in _groups) {
      final feats = _featuresOf(entry, g.types);
      if (feats.isNotEmpty) {
        blocks.add((g.title, g.description, _pack([for (final f in feats) (f.type, f.start, f.end)])));
      }
    }
    final observed = _observedRuns(entry);
    if (observed.isNotEmpty) {
      blocks.add((
        _observedTitle,
        'Helices, strands and turns observed in PDB structures (merged over all entries)',
        _pack(observed),
      ));
    }
    if (blocks.isEmpty) {
      return const Text('No positional features annotated in UniProt.');
    }
    final names = blocks.map((b) => b.$1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Annotated features (UniProt)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final name in names)
              FilterChip(
                visualDensity: VisualDensity.compact,
                label: Text(name),
                selected: !_hidden.contains(name),
                onSelected: (_) => setState(() {
                  if (!_hidden.remove(name)) {
                    _hidden.add(name);
                  }
                }),
              ),
            TextButton(onPressed: () => setState(_hidden.clear), child: const Text('Show all')),
            TextButton(onPressed: () => setState(() => _hidden.addAll(names)), child: const Text('Hide all')),
          ],
        ),
        Row(
          children: [
            SizedBox(
              width: _labelWidth,
              child: Text('Residues $start-$end ($span aa)', style: Theme.of(context).textTheme.bodySmall),
            ),
            Expanded(
              child: RangeSlider(
                min: 1,
                max: max,
                values: widget.window,
                onChanged: (v) => widget.onWindowChanged(RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
              ),
            ),
            TextButton(
              onPressed: () => widget.onWindowChanged(RangeValues(1, max)),
              child: const Text('Reset'),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final plotWidth = (constraints.maxWidth - _labelWidth).clamp(1.0, double.infinity);
            int? residueAt(double dx) {
              final x = dx - _labelWidth;
              if (x < 0 || x > plotWidth) {
                return null;
              }
              return (start + (x / plotWidth * span).floor()).clamp(1, _n);
            }

            return MouseRegion(
              onHover: (e) => setState(() => _hover = residueAt(e.localPosition.dx)),
              onExit: (_) => setState(() => _hover = null),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapUp: (d) {
                  final residue = residueAt(d.localPosition.dx);
                  if (residue != null) {
                    widget.onWindowChanged(RangeValues(residue.toDouble(), residue.toDouble()));
                  }
                },
                child: Stack(
                  children: [
                    Column(
                      children: [for (final b in blocks) _trackBlock(b.$1, b.$2, b.$3, start, end)],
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
        _hoverDetails(context, entry),
      ],
    );
  }

  /// Tap inside the mutation track: select the closest mutation, zoom to it and scroll to the mutation table.
  /// Taps without a mutation nearby zoom to the tapped residue.
  void _onMutationTrackTap(double dx, double width) {
    final entry = _entry;
    if (entry == null || width <= 0) {
      return;
    }
    final start = widget.window.start.round();
    final end = widget.window.end.round();
    final span = (end - start + 1).clamp(1, _n);
    final residue = (start + (dx / width * span).floor()).clamp(1, _n);
    final tolerance = math.max(1, (4 / width * span).ceil());
    final candidates = _featuresOf(entry, _mutationTypes)
        .where((f) => f.start - tolerance <= residue && f.end + tolerance >= residue)
        .toList()
      ..sort((a, b) => (a.start - residue).abs().compareTo((b.start - residue).abs()));
    if (candidates.isEmpty) {
      widget.onWindowChanged(RangeValues(residue.toDouble(), residue.toDouble()));
      return;
    }
    final hit = candidates.first;
    setState(() => _selectedMutation = hit.start);
    widget.onWindowChanged(_windowAround(hit.start));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _mutationTableKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 300));
      }
    });
  }

  RangeValues _windowAround(int residue) =>
      RangeValues(math.max(1, residue - 10).toDouble(), math.min(_n, residue + 10).toDouble());

  Widget _trackBlock(String title, String tooltip, List<_Placed> placed, int start, int end) {
    final hidden = _hidden.contains(title);
    final lanes = placed.isEmpty ? 1 : placed.map((p) => p.lane).reduce(math.max) + 1;
    final height = lanes * _laneHeight + 4;
    final types = placed.map((p) => p.type).toSet().toList()..sort();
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
                  onTap: () => setState(() {
                    if (!_hidden.remove(title)) {
                      _hidden.add(title);
                    }
                  }),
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
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final paint = CustomPaint(
                            size: Size.fromHeight(height),
                            painter: _FeaturePainter(
                              placed: placed,
                              start: start,
                              end: end,
                              laneHeight: _laneHeight,
                              colorOf: (t) => _typeColors[t] ?? Colors.grey,
                              selected: title == 'Mutations' ? _selectedMutation : null,
                            ),
                          );
                          if (title != 'Mutations') {
                            return paint;
                          }
                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (d) => _onMutationTrackTap(d.localPosition.dx, constraints.maxWidth),
                              child: paint,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          if (!hidden)
            Padding(
              padding: const EdgeInsets.only(left: _labelWidth, top: 2),
              child: Wrap(
                spacing: 10,
                runSpacing: 2,
                children: [
                  for (final t in types)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 12, height: 12, color: _typeColors[t] ?? Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          title == _observedTitle ? _observedLabel(t) : t,
                          style: const TextStyle(fontSize: 11),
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

  static String _observedLabel(String type) => switch (type) {
    'HELIX' => 'Helix',
    'STRAND' => 'Strand',
    _ => 'Turn',
  };

  Widget _hoverDetails(BuildContext context, UniProtEntry entry) {
    final r = _hover;
    if (r == null) {
      return const Text('Hover over the tracks for residue details, click to zoom to a residue.');
    }
    final seq = widget.protein.sequence.seq;
    final feats = [
      for (final f in entry.features ?? <UniProtFeature>[])
        if (f.start <= r && f.end >= r && !_hiddenInHover.contains(f.type)) f,
    ];
    final observed = widget.protein.observedSecondaryStructure(entry).values;
    final obs = r <= observed.length ? observed[r - 1] : '.';
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        Chip(label: Text('Residue $r ${r <= seq.length ? seq[r - 1] : '?'}')),
        if (obs != '.')
          Chip(
            label: Text('Observed: ${_observedLabel(obs == 'H' ? 'HELIX' : (obs == 'E' ? 'STRAND' : 'TURN'))}'),
            backgroundColor: _observedColors[obs]?.withValues(alpha: 0.35),
          ),
        for (final f in feats)
          Tooltip(
            message: f.description ?? '',
            child: Chip(
              label: Text(
                '${f.type}${f.description != null ? ': ${_short(f.description!)}' : ''}'
                '${f.original != null && f.variation != null ? ' (${f.original}→${f.variation})' : ''}',
              ),
              backgroundColor: (_typeColors[f.type] ?? Colors.grey).withValues(alpha: 0.35),
            ),
          ),
      ],
    );
  }

  static String _short(String s) => s.length > 50 ? '${s.substring(0, 50)}…' : s;

  // ---------------------------------------------------------------- mutations

  static const String _experimental = 'Experimental';
  static const String _curated = 'Curated / similarity';
  static const String _automatic = 'Automatic';

  /// Maps ECO evidence codes to one of three badges
  static String evidenceBadge(String? evidence) {
    if (evidence == null || evidence.isEmpty) {
      return '';
    }
    final codes = RegExp(r'ECO:(\d{7})').allMatches(evidence).map((m) => m.group(1)!).toSet();
    if (codes.contains('0000269')) {
      return _experimental;
    }
    if (codes.any(const {'0000250', '0000305', '0000303'}.contains)) {
      return _curated;
    }
    return codes.isEmpty ? '' : _automatic;
  }

  Widget _evidenceChip(String? evidence) {
    final badge = evidenceBadge(evidence);
    if (badge.isEmpty) {
      return const Text('-');
    }
    final color = switch (badge) {
      _experimental => Colors.green,
      _curated => Colors.blue,
      _ => Colors.grey,
    };
    return Tooltip(
      message: evidence!,
      child: Chip(
        visualDensity: VisualDensity.compact,
        label: Text(badge, style: const TextStyle(fontSize: 11)),
        backgroundColor: color.withValues(alpha: 0.25),
      ),
    );
  }

  Widget _buildMutationTable(BuildContext context, UniProtEntry entry) {
    final mutations = _featuresOf(entry, _mutationTypes)..sort((a, b) => a.start.compareTo(b.start));
    final seq = widget.protein.sequence.seq;
    return Column(
      key: _mutationTableKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mutations (${mutations.length})', style: Theme.of(context).textTheme.titleMedium),
        if (mutations.isEmpty)
          const Text('No mutagenesis or variant data annotated.')
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              showCheckboxColumn: false,
              columns: const [
                DataColumn(label: Text('Type')),
                DataColumn(label: Text('Position'), numeric: true),
                DataColumn(label: Text('Change')),
                DataColumn(label: Text('Description')),
                DataColumn(label: Text('Evidence')),
              ],
              rows: [
                for (final m in mutations)
                  DataRow(
                    selected: _selectedMutation == m.start,
                    onSelectChanged: (_) {
                      setState(() => _selectedMutation = m.start);
                      widget.onWindowChanged(_windowAround(m.start));
                    },
                    cells: [
                      DataCell(Text(m.type)),
                      DataCell(Text(m.start == m.end ? '${m.start}' : '${m.start}-${m.end}')),
                      DataCell(
                        Text(
                          m.original != null && m.variation != null
                              ? '${m.original}${m.start}${m.variation}'
                              : (m.start <= seq.length ? '${seq[m.start - 1]}${m.start}' : '-'),
                        ),
                      ),
                      DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(m.description ?? '-', softWrap: true),
                        ),
                      ),
                      DataCell(_evidenceChip(m.evidence)),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }


  // ---------------------------------------------------------------- references

  Widget _linkChip(String label, String url, {String? tooltip}) {
    return Tooltip(
      message: tooltip ?? url,
      child: ActionChip(
        visualDensity: VisualDensity.compact,
        avatar: const Icon(Icons.open_in_new, size: 14),
        label: Text(label),
        onPressed: () => launchUrlString(url),
      ),
    );
  }

  Widget _buildReferences(BuildContext context, UniProtEntry entry) {
    final refs = entry.crossReferences?.toList() ?? [];
    List<UniProtCrossReference> of(String db) => refs.where((r) => r.database == db).toList();
    final pdb = of('PDB');
    final interpro = of('InterPro');
    final pfam = of('Pfam');
    if (pdb.isEmpty && interpro.isEmpty && pfam.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    String prop(UniProtCrossReference r, int i) {
      final p = r.properties?.toList() ?? [];
      return i < p.length ? p[i] : '-';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cross-references', style: theme.textTheme.titleMedium),
        if (pdb.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('Structures (PDB)', style: theme.textTheme.titleSmall),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              showCheckboxColumn: false,
              columns: const [
                DataColumn(label: Text('PDB')),
                DataColumn(label: Text('Method')),
                DataColumn(label: Text('Resolution')),
                DataColumn(label: Text('Chains')),
              ],
              rows: [
                for (final r in pdb)
                  DataRow(
                    cells: [
                      DataCell(
                        InkWell(
                          onTap: () => launchUrlString('https://www.rcsb.org/structure/${r.identifier}'),
                          child: Text(
                            r.identifier,
                            style: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline),
                          ),
                        ),
                      ),
                      DataCell(Text(prop(r, 0))),
                      DataCell(Text(prop(r, 1))),
                      DataCell(Text(prop(r, 2))),
                    ],
                  ),
              ],
            ),
          ),
        ],
        if (interpro.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('InterPro', style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final r in interpro)
                _linkChip(
                  '${r.identifier} ${prop(r, 0)}',
                  'https://www.ebi.ac.uk/interpro/entry/InterPro/${r.identifier}/',
                ),
            ],
          ),
        ],
        if (pfam.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Pfam', style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final r in pfam)
                _linkChip(
                  '${r.identifier} ${prop(r, 0)}',
                  'https://www.ebi.ac.uk/interpro/entry/pfam/${r.identifier}/',
                ),
            ],
          ),
        ],
      ],
    );
  }
}

extension on List<UniProtEntry> {
  int indexWhereAccession(String accession) {
    final i = indexWhere((e) => e.accession == accession);
    return i < 0 ? 0 : i;
  }
}


class _FeaturePainter extends CustomPainter {
  final List<_Placed> placed;
  final int start;
  final int end;
  final double laneHeight;
  final Color Function(String type) colorOf;
  final int? selected;

  _FeaturePainter({
    required this.placed,
    required this.start,
    required this.end,
    required this.laneHeight,
    required this.colorOf,
    this.selected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final span = (end - start + 1).clamp(1, 1 << 30);
    final perResidue = size.width / span;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.grey.withValues(alpha: 0.08),
    );
    for (final p in placed) {
      if (p.end < start || p.start > end) {
        continue;
      }
      final a = math.max(p.start, start);
      final b = math.min(p.end, end);
      final x = (a - start) * perResidue;
      final w = math.max((b - a + 1) * perResidue, 2.0);
      final rect = Rect.fromLTWH(x, 2 + p.lane * laneHeight, w, laneHeight - 2);
      canvas.drawRect(rect, Paint()..color = colorOf(p.type));
      if (selected != null && p.start <= selected! && p.end >= selected!) {
        canvas.drawRect(
          rect.inflate(1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Colors.black,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FeaturePainter old) =>
      old.start != start || old.end != end || old.placed != placed || old.selected != selected;
}
