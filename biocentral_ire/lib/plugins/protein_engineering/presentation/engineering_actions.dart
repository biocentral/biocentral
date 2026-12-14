import 'dart:async';
import 'dart:convert';

import 'package:biocentral/plugins/protein_engineering/bloc/engineering_commands.dart';
import 'package:biocentral/plugins/protein_engineering/domain/engineering_repository.dart';
import 'package:biocentral/plugins/protein_engineering/domain/round_export.dart';
import 'package:biocentral/plugins/protein_engineering/domain/round_import.dart';
import 'package:biocentral/plugins/protein_engineering/model/engineering_campaign.dart';
import 'package:biocentral/sdk/biocentral_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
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
