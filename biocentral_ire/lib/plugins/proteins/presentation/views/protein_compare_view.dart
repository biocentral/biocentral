import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:biocentral/sdk/model/protein_comparison.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_tooltip.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';

/// Compare mode: predictions vs. UniProt annotations, grouped per task (structure, function, localization).
/// UniProt is reference data of varying reliability, not ground truth: the ECO badge shows the evidence level.
class ProteinCompareView extends StatefulWidget {
  final BiocentralProtein protein;

  const ProteinCompareView({required this.protein, super.key});

  @override
  State<ProteinCompareView> createState() => _ProteinCompareViewState();
}

class _ProteinCompareViewState extends State<ProteinCompareView> {
  int _tolerance = 3;
  int _entryIndex = 0;

  @override
  Widget build(BuildContext context) {
    final protein = widget.protein;
    final entries = protein.uniprot?.entries.toList() ?? <UniProtEntry>[];
    if (!protein.hasAnalysis || entries.isEmpty) {
      return const Text('Run the protein analysis first: comparison needs predictions and UniProt annotations.');
    }
    final entry = entries[_entryIndex.clamp(0, entries.length - 1)];
    final theme = Theme.of(context);
    final sequenceMatches = entry.sequence == protein.sequence.seq;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (entries.length > 1)
              DropdownButton<int>(
                value: _entryIndex.clamp(0, entries.length - 1),
                items: [for (int i = 0; i < entries.length; i++) DropdownMenuItem(value: i, child: Text(entries[i].accession))],
                onChanged: (v) => setState(() => _entryIndex = v ?? 0),
              )
            else
              Chip(label: Text('UniProt ${entry.accession}')),
            BiocentralTooltip(
              message: 'Maximum shift of a segment start and end (in residues) that still counts as a match',
              child: const Text('Segment tolerance:'),
            ),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 2, label: Text('2')),
                ButtonSegment(value: 3, label: Text('3')),
                ButtonSegment(value: 5, label: Text('5')),
              ],
              selected: {_tolerance},
              onSelectionChanged: (s) => setState(() => _tolerance = s.first),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'UniProt annotations are reference data, not ground truth. Many are derived from PDB entries or automatic '
          'predictions; the evidence badge shows how reliable each source is. Residues without annotation are skipped, '
          'and every score shows its coverage.',
          style: theme.textTheme.bodySmall,
        ),
        if (!sequenceMatches)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'The UniProt sequence differs from the analyzed sequence, positions may be shifted. Comparison is disabled.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            ),
          )
        else ...[
          const SizedBox(height: 12),
          _section(context, 'Structure', _structure(context, protein, entry)),
          _section(context, 'Function', _function(context, protein, entry)),
          _section(context, 'Localization', _localization(context, protein, entry)),
        ],
      ],
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  /// Evidence badges of the used annotations, as counts per badge
  Widget _evidence(List<String?> evidences) {
    final counts = <String, int>{};
    for (final e in evidences) {
      final badge = evidenceBadge(e);
      if (badge.isNotEmpty) {
        counts[badge] = (counts[badge] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 4,
      children: [
        for (final c in counts.entries)
          BiocentralTooltip(
            message: 'UniProt evidence level (ECO) of the annotations used: ${c.key}',
            child: Chip(
              visualDensity: VisualDensity.compact,
              label: Text('${c.key} ×${c.value}', style: const TextStyle(fontSize: 11)),
              backgroundColor: switch (c.key) {
                'Experimental' => Colors.green,
                'Curated / similarity' => Colors.blue,
                _ => Colors.grey,
              }.withValues(alpha: 0.25),
            ),
          ),
      ],
    );
  }

  Widget _scoreRow(String title, String tooltip, Agreement a, {List<String?> evidences = const [], String unit = 'residues'}) {
    final rate = a.rate;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          BiocentralTooltip(message: tooltip, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(rate == null ? 'n/a' : '${(rate * 100).toStringAsFixed(1)}%  (${a.agree}/${a.compared})'),
          Text('coverage ${(a.coverage * 100).toStringAsFixed(1)}% of ${a.total} $unit', style: Theme.of(context).textTheme.bodySmall),
          _evidence(evidences),
        ],
      ),
    );
  }

  Widget _statusIcon(CheckStatus s) => switch (s) {
    CheckStatus.agree => const Icon(Icons.check_circle, color: Colors.green, size: 18),
    CheckStatus.disagree => const Icon(Icons.warning_amber, color: Colors.orange, size: 18),
    CheckStatus.notAssessable => const Icon(Icons.help_outline, color: Colors.grey, size: 18),
  };

  Widget _line(CheckStatus status, String title, String details, {List<String?> evidences = const []}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _statusIcon(status),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(details),
          _evidence(evidences),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ structure

  List<Widget> _structure(BuildContext context, BiocentralProtein p, UniProtEntry e) {
    final ss = ProteinComparison.secondaryStructure(p, e);
    final signal = ProteinComparison.signal(p, e, _tolerance);
    final tm = ProteinComparison.transmembrane(p, e, _tolerance);
    final uniOnly = signal.outcome == SegmentOutcome.onlyUniProt;
    final signalStatus = switch (signal.outcome) {
      SegmentOutcome.match || SegmentOutcome.neither => CheckStatus.agree,
      _ => CheckStatus.disagree,
    };
    final signalText = switch (signal.outcome) {
      SegmentOutcome.neither => 'No signal peptide predicted or annotated',
      SegmentOutcome.onlyUniProt => 'Annotated ${signal.uniprot} but not predicted',
      SegmentOutcome.onlyPrediction => 'Predicted ${signal.predicted} but not annotated in UniProt',
      _ => 'Predicted ${signal.predicted} vs. UniProt ${signal.uniprot} '
          '(end shift ${signal.predicted!.end - signal.uniprot!.end}, tolerance ±$_tolerance)',
    };
    return [
      _scoreRow(
        'Secondary structure (3-state)',
        'Share of annotated residues where the predicted state (H/E/L) equals the UniProt state. TURN counts as loop. '
            'Only residues observed in PDB structures are annotated: mostly ordered, well folded regions. '
            'This overestimates the performance on the whole protein.',
        ss.agreement,
        evidences: ss.evidences,
      ),
      _MismatchStrip(mismatch: ss.mismatch),
      Text(
        'Green = agree, red = disagree, empty = not annotated in UniProt (skipped).',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const Divider(),
      _line(signalStatus, 'Signal peptide', signalText, evidences: [signal.evidence]),
      if (signal.chainConsistent != null)
        _line(
          signal.chainConsistent! && (signal.predictedMatchesChain ?? true) ? CheckStatus.agree : CheckStatus.disagree,
          'Chain check',
          'UniProt processing ${signal.chainConsistent! ? 'is' : 'is not'} consistent with the signal peptide'
              '${signal.predictedMatchesChain == null ? '' : '; predicted end ${signal.predictedMatchesChain! ? 'matches' : 'does not match'} the mature chain boundary at ${signal.chainBoundary}'}',
        ),
      if (uniOnly && signal.predicted == null) const SizedBox.shrink(),
      _line(
        tm.uniprot.isEmpty
            ? (tm.predicted.isEmpty ? CheckStatus.agree : CheckStatus.disagree)
            : (tm.matched == tm.uniprot.length && tm.predictedUnmatched == 0 ? CheckStatus.agree : CheckStatus.disagree),
        'Transmembrane segments',
        tm.uniprot.isEmpty
            ? 'UniProt: none, TMbed: ${tm.predicted.length}'
            : '${tm.matched}/${tm.uniprot.length} UniProt segments matched (±$_tolerance), '
                '${tm.predictedUnmatched} extra predicted segments',
        evidences: tm.evidences,
      ),
    ];
  }

  // ------------------------------------------------------------ function

  List<Widget> _function(BuildContext context, BiocentralProtein p, UniProtEntry e) {
    final binding = ProteinComparison.binding(p, e);
    final matrices = ProteinComparison.variantConservation(p, e);
    return [
      Text('Binding site recall (BindEmbed)', style: Theme.of(context).textTheme.titleSmall),
      for (final b in [...binding.perClass, binding.any])
        _scoreRow(
          b.label,
          '${b.explanation}.\nRecall = share of annotated sites that are predicted. Only recall is reported, '
              'because a predicted site without UniProt annotation is unknown, not wrong (UniProt is incomplete), '
              'so precision would be misleading.',
          b.recall,
          evidences: binding.evidences,
          unit: 'annotated sites',
        ),
      const Divider(),
      Text('Conservation at variants (VESPA)', style: Theme.of(context).textTheme.titleSmall),
      if (matrices.isEmpty)
        const Text('No variants with a conservation prediction available.')
      else ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: BiocentralTooltip(
            message: 'For each variant, the derived effect of its annotation is compared with the conservation class '
                'predicted by VESPA at the variant position. Detrimental or pathogenic variants are expected to sit at '
                'conserved residues, benign or neutral ones at variable ones. Note that mutagenesis sites are chosen by '
                'experimenters at functional residues, so high conservation is expected and not a validation.',
            child: Text(
              'Effect annotation vs. predicted conservation class, split by variant type:',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        for (final m in matrices) _conservationMatrix(m),
      ],
    ];
  }

  /// Confusion matrix of variant effects (rows) vs. VESPA conservation classes (columns).
  Widget _conservationMatrix(VariantConservationMatrix m) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${m.title} (${m.total} variants)', style: Theme.of(context).textTheme.titleSmall),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              showCheckboxColumn: false,
              columns: [
                const DataColumn(label: Text('Effect')),
                for (final c in m.columns) DataColumn(label: Text(c), numeric: true),
              ],
              rows: [
                for (int i = 0; i < m.rows.length; i++)
                  DataRow(
                    cells: [
                      DataCell(
                        BiocentralTooltip(
                          message: m.rows[i].description,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 12, height: 12, color: m.rows[i].color),
                              const SizedBox(width: 6),
                              Text(m.rows[i].label),
                            ],
                          ),
                        ),
                      ),
                      for (int j = 0; j < m.columns.length; j++)
                        DataCell(
                          Text(
                            '${m.counts[i][j]}',
                            style: m.counts[i][j] == 0
                                ? TextStyle(color: Theme.of(context).disabledColor)
                                : const TextStyle(fontWeight: FontWeight.w600),
                          ),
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

  // ------------------------------------------------------------ localization

  List<Widget> _localization(BuildContext context, BiocentralProtein p, UniProtEntry e) {
    return [
      for (final r in ProteinComparison.localization(p, e)) _line(r.status, r.title, r.details, evidences: [r.evidence]),
    ];
  }
}

/// Compact strip showing agreement per residue
class _MismatchStrip extends StatelessWidget {
  final String mismatch;

  const _MismatchStrip({required this.mismatch});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      width: double.infinity,
      child: CustomPaint(painter: _MismatchPainter(mismatch)),
    );
  }
}

class _MismatchPainter extends CustomPainter {
  final String mismatch;

  _MismatchPainter(this.mismatch);

  @override
  void paint(Canvas canvas, Size size) {
    if (mismatch.isEmpty) {
      return;
    }
    final w = size.width / mismatch.length;
    final agree = Paint()..color = const Color(0xFF3CB676);
    final disagree = Paint()..color = const Color(0xFFDC2626);
    int i = 0;
    while (i < mismatch.length) {
      final c = mismatch[i];
      int j = i;
      while (j < mismatch.length && mismatch[j] == c) {
        j++;
      }
      if (c != '.') {
        canvas.drawRect(Rect.fromLTRB(i * w, 0, j * w, size.height), c == '=' ? agree : disagree);
      }
      i = j;
    }
  }

  @override
  bool shouldRepaint(covariant _MismatchPainter old) => old.mismatch != mismatch;
}
