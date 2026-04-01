import 'package:flutter/material.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Bottom sheet for selecting complements when adding a product to the cart.
///
/// Returns selected [List<Complement>] on "Añadir", empty list on "Sin extras",
/// or null on dismiss.
class ComplementSelectionSheet extends StatefulWidget {
  const ComplementSelectionSheet({
    required this.product,
    required this.complements,
    super.key,
  });

  final Product product;
  final List<Complement> complements;

  /// Shows the sheet and returns selected complements, or null if dismissed.
  static Future<List<Complement>?> show({
    required BuildContext context,
    required Product product,
    required List<Complement> complements,
  }) {
    return showModalBottomSheet<List<Complement>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ComplementSelectionSheet(
        product: product,
        complements: complements,
      ),
    );
  }

  @override
  State<ComplementSelectionSheet> createState() =>
      _ComplementSelectionSheetState();
}

class _ComplementSelectionSheetState extends State<ComplementSelectionSheet> {
  final _selected = <String>{};

  double get _extrasTotal => widget.complements
      .where((c) => _selected.contains(c.id))
      .fold<double>(0, (sum, c) => sum + c.price.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: product name and base price
            Text(
              widget.product.name.value,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              '${context.l10n.posComplementsBasePrice}: '
              '€${widget.product.pvp.toFixedString()}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // Complement checklist
            ...widget.complements.map((complement) {
              final isSelected = _selected.contains(complement.id);
              return CheckboxListTile(
                value: isSelected,
                onChanged: (_) => setState(() {
                  isSelected
                      ? _selected.remove(complement.id)
                      : _selected.add(complement.id);
                }),
                title: Text(complement.name.value),
                subtitle: Text('+€${complement.price.toFixedString()}'),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),

            const SizedBox(height: 16),

            // Extras total — only visible when at least one complement
            // is selected
            if (_selected.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${context.l10n.posComplementsExtrasTotal}: '
                  '+€${_extrasTotal.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.end,
                ),
              ),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).pop(<Complement>[]),
                    child: Text(context.l10n.posComplementsNoExtras),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final selected = widget.complements
                          .where((c) => _selected.contains(c.id))
                          .toList();
                      Navigator.of(context).pop(selected);
                    },
                    child: Text(context.l10n.posComplementsAdd),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
