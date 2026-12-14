import 'dart:math';

import 'package:biocentral/plugins/protein_engineering/domain/round_preparation.dart';
import 'package:biocentral/plugins/protein_engineering/model/engineering_campaign.dart';
import 'package:biocentral/sdk/biocentral_sdk.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Collects round parameters and hands validated request to [onSubmit].
class EngineeringSuggestRoundPage extends StatefulWidget {
  final EngineeringCampaign campaign;
  final ValueChanged<({ActiveLearningEngineeringCampaignConfig campaignConfig, ActiveLearningEngineeringIterationConfig iteration})> onSubmit;
  final VoidCallback onCancel;

  const EngineeringSuggestRoundPage({
    required this.campaign,
    required this.onSubmit,
    required this.onCancel,
    super.key,
  });

  @override
  State<EngineeringSuggestRoundPage> createState() => _EngineeringSuggestRoundPageState();
}

class _EngineeringSuggestRoundPageState extends State<EngineeringSuggestRoundPage> {
  final _nMutations = TextEditingController(text: '$engineeringDefaultNMutations');
  final _nSubstitutions = TextEditingController(text: '$engineeringDefaultNSubstitutions');
  int _suggestions = 8;
  double _coefficient = 0.5;
  bool _wildtype = true;
  final Set<String> _variants = {};
  String? _error;

  @override
  void dispose() {
    _nMutations.dispose();
    _nSubstitutions.dispose();
    super.dispose();
  }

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
      widget.onSubmit((campaignConfig: campaignConfig, iteration: iteration));
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final measured = widget.campaign.measurements.values.where((variant) => variant.fitness != null).toList();
    final variants = _measuredVariants;
    final bases = _baseSequences;
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      children: [
        BiocentralPageHeader(
          title: 'Suggest next round',
          description: 'Using ${measured.length} ${measured.length == 1 ? 'measurement' : 'measurements'}.',
        ),
        const SizedBox(height: 24),
        BiocentralSectionCard(
          title: 'Build variants from',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                  constraints: const BoxConstraints(maxHeight: 240),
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
              const SizedBox(height: 8),
              Text('${bases.length} starting ${bases.length == 1 ? 'sequence' : 'sequences'} selected'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BiocentralSectionCard(
          title: 'Round settings',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Number of suggestions'),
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
              const SizedBox(height: 12),
              const Text('Exploration–exploitation balance'),
              Slider(
                value: _coefficient,
                divisions: 10,
                label: _coefficient.toStringAsFixed(1),
                onChanged: (value) => setState(() => _coefficient = value),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text('Suggest more confident mutants'), Text('Suggest more uncertain mutants')],
              ),
              ExpansionTile(
                title: const Text('Advanced settings'),
                tilePadding: EdgeInsets.zero,
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CountField(
                    controller: _nMutations,
                    label: 'Computationally evaluated variants',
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
            ],
          ),
        ),
        if (measured.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: BiocentralNotice(message: 'Enter at least one measured fitness before running a round.'),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: BiocentralNotice(message: _error!, icon: Icons.error_outline),
          ),
        const SizedBox(height: 24),
        Row(
          children: [
            OutlinedButton(onPressed: widget.onCancel, child: const Text('Cancel')),
            const Spacer(),
            ElevatedButton(
              onPressed: measured.isEmpty || bases.isEmpty ? null : _submit,
              child: const Text('Suggest variants'),
            ),
          ],
        ),
      ],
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
