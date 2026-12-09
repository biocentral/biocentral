import 'package:flutter/material.dart';

/// Navigation between entities: `<- [Entity ID, click to search] ->`
/// Scales to large databases, as only a filtered, capped list of ids is shown in the search dialog.
class BiocentralEntityNavigator extends StatelessWidget {
  static const int maxSearchResults = 50;

  final List<String> entityIds;
  final String? selectedId;
  final void Function(String id) onSelected;
  final String entityLabel;

  const BiocentralEntityNavigator({
    required this.entityIds,
    required this.selectedId,
    required this.onSelected,
    this.entityLabel = 'Protein',
    super.key,
  });

  int get _index => selectedId == null ? -1 : entityIds.indexOf(selectedId!);

  void _step(int delta) {
    if (entityIds.isEmpty) {
      return;
    }
    final int index = _index;
    final int next = index < 0 ? 0 : (index + delta) % entityIds.length;
    onSelected(entityIds[next < 0 ? next + entityIds.length : next]);
  }

  Future<void> _openSearch(BuildContext context) async {
    final String? picked = await showDialog<String>(
      context: context,
      builder: (context) => _EntitySearchDialog(entityIds: entityIds, entityLabel: entityLabel),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool empty = entityIds.isEmpty;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Previous',
          icon: const Icon(Icons.arrow_back),
          onPressed: empty ? null : () => _step(-1),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: empty ? null : () => _openSearch(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.search, size: 18),
                const SizedBox(width: 6),
                Text(selectedId ?? 'Select $entityLabel', style: theme.textTheme.titleMedium),
                if (_index >= 0) ...[
                  const SizedBox(width: 8),
                  Text('(${_index + 1}/${entityIds.length})', style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next',
          icon: const Icon(Icons.arrow_forward),
          onPressed: empty ? null : () => _step(1),
        ),
      ],
    );
  }
}

class _EntitySearchDialog extends StatefulWidget {
  final List<String> entityIds;
  final String entityLabel;

  const _EntitySearchDialog({required this.entityIds, required this.entityLabel});

  @override
  State<_EntitySearchDialog> createState() => _EntitySearchDialogState();
}

class _EntitySearchDialogState extends State<_EntitySearchDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final matches = widget.entityIds
        .where((id) => q.isEmpty || id.toLowerCase().contains(q))
        .take(BiocentralEntityNavigator.maxSearchResults)
        .toList();
    return AlertDialog(
      title: Text('Search ${widget.entityLabel}'),
      content: SizedBox(
        width: 400,
        height: 400,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'ID'),
              onChanged: (value) => setState(() => _query = value),
              onSubmitted: (_) {
                if (matches.isNotEmpty) {
                  Navigator.of(context).pop(matches.first);
                }
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) => ListTile(
                  dense: true,
                  title: Text(matches[index]),
                  onTap: () => Navigator.of(context).pop(matches[index]),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel'))],
    );
  }
}
