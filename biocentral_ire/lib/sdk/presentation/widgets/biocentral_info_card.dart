import 'package:flutter/material.dart';

/// Small summary card with label, value, optional sub text and optional explanatory tooltip
class BiocentralInfoCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final String? tooltip;

  const BiocentralInfoCard({required this.label, required this.value, this.sub, this.tooltip, super.key});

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
