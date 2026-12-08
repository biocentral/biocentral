import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:biocentral/plugins/protein_engineering/bloc/engineering_commands.dart';
import 'package:biocentral/plugins/protein_engineering/domain/engineering_repository.dart';
import 'package:biocentral/plugins/protein_engineering/domain/round_export.dart';
import 'package:biocentral/plugins/protein_engineering/domain/round_import.dart';
import 'package:biocentral/plugins/protein_engineering/domain/round_preparation.dart';
import 'package:biocentral/plugins/protein_engineering/model/engineering_campaign.dart';
import 'package:biocentral/sdk/biocentral_sdk.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:universal_io/io.dart';

/// Presents input and file errors without changing command or repository state.
Future<void> performEngineeringAction(BuildContext context, FutureOr<void> Function() action) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
  }
}

/// Dispatches through the shared runner; sidebar and page controls share this path.
void submitEngineeringCommand(BuildContext context, BiocentralCommand command) {
  context.read<BiocentralCommandBloc>().add(
    BiocentralCommandExecuteEvent(
      command: command,
      visualizeResult: (log) => BiocentralStatusIndicator(metaData: log.metaData),
      autoAccept: true,
    ),
  );
}

/// Reads exact input bytes without changing campaign state.
Future<EngineeringInput?> pickEngineeringInput(String format) async {
  final result = await FilePicker.platform.pickFiles(withData: true);
  if (result == null) return null;
  final file = result.files.single;
  if (file.bytes == null) throw const FormatException('Could not read selected file.');
  return EngineeringInput(name: file.name, format: format, bytes: file.bytes!);
}

typedef _RoundSubmission = ({
  ActiveLearningEngineeringCampaignConfig campaignConfig,
  ActiveLearningEngineeringIterationConfig iteration,
});

/// Collects round parameters and dispatches exactly the validated request.
Future<void> showEngineeringRoundDialog(BuildContext context, EngineeringCampaign campaign) async {
  final submission = await showDialog<_RoundSubmission>(
    context: context,
    builder: (_) => _EngineeringRoundDialog(campaign: campaign),
  );
  if (!context.mounted || submission == null) return;
  submitEngineeringCommand(
    context,
    RunEngineeringRoundCommand(
      apiRepository: context.read<BiocentralAPIRepository>(),
      repository: context.read<EngineeringRepository>(),
      campaign: campaign,
      campaignConfig: submission.campaignConfig,
      iteration: submission.iteration,
    ),
  );
}

class _EngineeringRoundDialog extends StatefulWidget {
  final EngineeringCampaign campaign;

  const _EngineeringRoundDialog({required this.campaign});

  @override
  State<_EngineeringRoundDialog> createState() => _EngineeringRoundDialogState();
}

class _EngineeringRoundDialogState extends State<_EngineeringRoundDialog> {
  final _custom = TextEditingController();
  final _nMutations = TextEditingController(text: '$engineeringDefaultNMutations');
  final _nSubstitutions = TextEditingController(text: '$engineeringDefaultNSubstitutions');
  int _suggestions = 8;
  double _coefficient = 0.5;
  bool _wildtype = true;
  final Set<String> _variants = {};
  String? _error;

  @override
  void dispose() {
    _custom.dispose();
    _nMutations.dispose();
    _nSubstitutions.dispose();
    super.dispose();
  }

  /// Measured variants other than the wildtype, best first.
  List<MeasuredVariant> get _measuredVariants {
    final maximize = widget.campaign.config.optimizationMode == ActiveLearningOptimizationMode.MAXIMIZE;
    return widget.campaign.measurements.values
        .where((variant) => variant.fitness != null && variant.sequence != widget.campaign.wildtypeSequence)
        .toList()
      ..sort((a, b) => maximize ? b.fitness!.compareTo(a.fitness!) : a.fitness!.compareTo(b.fitness!));
  }

  List<String> get _baseSequences => {
    if (_wildtype) widget.campaign.wildtypeSequence,
    for (final variant in _measuredVariants)
      if (_variants.contains(variant.sequence)) variant.sequence,
    for (final line in _custom.text.split('\n'))
      if (line.replaceAll(RegExp(r'\s'), '').toUpperCase() case final sequence when sequence.isNotEmpty) sequence,
  }.toList();

  void _submit() {
    final bases = _baseSequences;
    if (bases.isEmpty) return;
    try {
      final campaignConfig = prepareRoundCampaignConfig(widget.campaign);
      final iteration = prepareRoundIterationConfig(
        campaign: widget.campaign,
        baseSequences: bases,
        nSuggestions: _suggestions,
        coefficient: _coefficient,
        nMutations:
            int.tryParse(_nMutations.text) ??
            (throw const FormatException('Enter how many candidates to score per round.')),
        nSubstitutions:
            int.tryParse(_nSubstitutions.text) ??
            (throw const FormatException('Enter how many substitutions each candidate carries.')),
      );
      checkReachableCandidates(campaignConfig, iteration);
      Navigator.of(context).pop((campaignConfig: campaignConfig, iteration: iteration));
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final measured = widget.campaign.measurements.values.where((variant) => variant.fitness != null).toList();
    final variants = _measuredVariants;
    final bases = _baseSequences;
    return BiocentralWorkspaceDialog(
      title: 'Suggest next round',
      subtitle: 'Using ${measured.length} measurements.',
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: measured.isEmpty || bases.isEmpty ? null : _submit,
          child: const Text('Suggest variants'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('How many variants can you test this round?'),
          Row(
            children: [
              IconButton(
                onPressed: _suggestions > 1 ? () => setState(() => _suggestions--) : null,
                icon: const Icon(Icons.remove),
              ),
              Text('$_suggestions'),
              IconButton(onPressed: () => setState(() => _suggestions++), icon: const Icon(Icons.add)),
            ],
          ),
          const Text('Exploration–exploitation balance'),
          Slider(
            value: _coefficient,
            divisions: 10,
            label: _coefficient.toStringAsFixed(1),
            onChanged: (value) => setState(() => _coefficient = value),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text('Prioritize predicted performance'), Text('Explore uncertain variants')],
          ),
          const SizedBox(height: 12),
          const Text('Build variants from'),
          CheckboxListTile(
            value: _wildtype,
            title: const Text('Wildtype'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (value) => setState(() {
              _wildtype = value!;
              _error = null;
            }),
          ),
          if (variants.isNotEmpty) ...[
            const Text('Measured variants (best first)'),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final variant in variants)
                    CheckboxListTile(
                      value: _variants.contains(variant.sequence),
                      title: Text('${variant.seqId} (${variant.fitness!.toStringAsFixed(2)})'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (value) => setState(() {
                        value! ? _variants.add(variant.sequence) : _variants.remove(variant.sequence);
                        _error = null;
                      }),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _custom,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Pasted sequences, one per line (${widget.campaign.wildtypeSequence.length} residues)',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 8),
          Text('${bases.length} starting ${bases.length == 1 ? 'sequence' : 'sequences'} selected'),
          ExpansionTile(
            title: const Text('Advanced settings'),
            tilePadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CountField(
                controller: _nMutations,
                label: 'Candidates scored per round',
                step: 100,
                onChanged: () => setState(() => _error = null),
              ),
              const SizedBox(height: 8),
              _CountField(
                controller: _nSubstitutions,
                label: 'Substitutions per candidate',
                onChanged: () => setState(() => _error = null),
              ),
            ],
          ),
          if (measured.isEmpty) const Text('Enter at least one measured fitness before running a round.'),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ],
      ),
    );
  }
}

/// A labelled integer text field with − and + buttons that change its value by [step], never below 1.
class _CountField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int step;
  final VoidCallback onChanged;

  const _CountField({required this.controller, required this.label, required this.onChanged, this.step = 1});

  void _set(int value) {
    controller.text = '${max(value, 1)}';
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final value = int.tryParse(controller.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Row(
          children: [
            IconButton(
              onPressed: value != null && value > 1 ? () => _set(value - step) : null,
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                onChanged: (_) => onChanged(),
              ),
            ),
            IconButton(onPressed: () => _set(value == null ? 1 : value + step), icon: const Icon(Icons.add)),
          ],
        ),
      ],
    );
  }
}

/// Previews a CSV import, then records its original bytes with accepted measurements.
Future<void> importEngineeringMeasurements(BuildContext context, EngineeringCampaign campaign) async {
  final input = await pickEngineeringInput('csv');
  if (!context.mounted || input == null) return;
  final parsed = parseMeasurementsCsv(utf8.decode(input.bytes), campaign);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => BiocentralWorkspaceDialog(
      title: 'Import measurements',
      subtitle: input.name,
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: parsed.canImport ? () => Navigator.of(context).pop(true) : null,
          child: const Text('Import'),
        ),
      ],
      child: Text(
        parsed.errors.isEmpty
            ? '${parsed.newMeasurements.length} measurements ready.\n'
                  '${parsed.alreadyMeasured} already measured; ${parsed.blank} blank rows.'
            : parsed.errors.join('\n'),
      ),
    ),
  );
  if (!context.mounted || confirmed != true) return;
  submitEngineeringCommand(
    context,
    AddEngineeringMeasurementsCommand(
      repository: context.read<EngineeringRepository>(),
      campaign: campaign,
      measurements: parsed.newMeasurements,
      input: input,
    ),
  );
}

/// Uploads a matching structure as a logged change, retaining the exact source bytes.
Future<void> uploadEngineeringStructure(BuildContext context, EngineeringCampaign campaign) async {
  final input = await pickEngineeringInput('mmcif');
  if (!context.mounted || input == null) return;
  submitEngineeringCommand(
    context,
    UploadWildtypeStructureCommand(repository: context.read<EngineeringRepository>(), campaign: campaign, input: input),
  );
}

/// Saves a bench worksheet without changing scientific campaign state.
Future<void> exportEngineeringRoundForBench(EngineeringRound round) async {
  final path = await FilePicker.platform.saveFile(fileName: 'round_${round.sentConfig.iteration}.csv');
  if (path != null) await File(path).writeAsString(roundCandidatesToCsv(round));
}
