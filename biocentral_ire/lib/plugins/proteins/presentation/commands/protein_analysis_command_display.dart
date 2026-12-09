import 'package:biocentral/plugins/proteins/bloc/proteins_commands.dart';
import 'package:biocentral/plugins/proteins/domain/protein_repository.dart';
import 'package:biocentral/sdk/biocentral_sdk.dart';
import 'package:biocentral/sdk/bloc/biocentral_command_availability.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_command_widget.dart';
import 'package:biocentral/sdk/presentation/widgets/biocentral_drop_down_menu.dart';
import 'package:biocentral/sdk/util/widget_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProteinAnalysisCommandDisplay extends StatefulWidget {
  const ProteinAnalysisCommandDisplay({super.key});

  @override
  State<ProteinAnalysisCommandDisplay> createState() => _ProteinAnalysisCommandDisplayState();
}

class _ProteinAnalysisCommandDisplayState extends State<ProteinAnalysisCommandDisplay> {
  static const String _allProteins = '__all__';
  static const Map<String, String> _embedders = {
    'facebook/esm2_t33_650M_UR50D': 'ESM-2 650M',
    'facebook/esm2_t30_150M_UR50D': 'ESM-2 150M',
    'facebook/esm2_t12_35M_UR50D': 'ESM-2 35M',
    'facebook/esm2_t6_8M_UR50D': 'ESM-2 8M',
  };

  String _selectedProtein = _allProteins;
  String _selectedEmbedder = ProteinAnalysisCommand.defaultPlm;

  ProteinAnalysisCommand? collectCommand() {
    return ProteinAnalysisCommand(
      apiRepository: context.read(),
      proteinRepository: context.read<ProteinRepository>(),
      proteinId: _selectedProtein == _allProteins ? null : _selectedProtein,
      plmName: _selectedEmbedder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final BiocentralAPIRepository apiRepository = context.read();
    return StreamBuilder(
      initialData: apiRepository.currentHealth,
      stream: apiRepository.healthStatusStream,
      builder: (context, asyncSnapshot) {
        final availability = BiocentralCommandAvailability.fromHealth(asyncSnapshot.data ?? []);
        return BiocentralCommandWidget(
          icon: const Icon(Icons.biotech),
          name: 'Analyze proteins',
          description: 'Run a full protein analysis (predictions, perplexity, physico-chemical properties) '
              'for one or all proteins',
          executeButtonLabel: 'Analyze',
          parameterSelection: buildParameterSelection,
          collectCommand: collectCommand,
          visualizeResult: BiocentralCommandWidget.visualizeDatabaseResult,
          commandAvailability: availability,
        );
      },
    );
  }

  Widget buildParameterSelection() {
    final ProteinRepository proteinRepository = context.read();
    final proteinIds = proteinRepository.databaseToMap().keys.toList();
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          BiocentralDropdownMenu<String>(
            label: const Text('Protein'),
            initialSelection: _selectedProtein,
            dropdownMenuEntries: [
              const DropdownMenuEntry(value: _allProteins, label: 'All proteins'),
              ...proteinIds.map((id) => DropdownMenuEntry(value: id, label: id)),
            ],
            onSelected: (value) => setState(() => _selectedProtein = value ?? _allProteins),
          ),
          BiocentralDropdownMenu<String>(
            label: const Text('Embedder for perplexity'),
            initialSelection: _selectedEmbedder,
            dropdownMenuEntries:
                _embedders.entries.map((e) => DropdownMenuEntry(value: e.key, label: e.value)).toList(),
            onSelected: (value) => setState(() => _selectedEmbedder = value ?? ProteinAnalysisCommand.defaultPlm),
          ),
        ].withPadding(const Padding(padding: EdgeInsetsGeometry.all(8.0))),
      ),
    );
  }
}
