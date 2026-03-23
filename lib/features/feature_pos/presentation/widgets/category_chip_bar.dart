import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';

/// Horizontal scrollable bar of category chips.
///
/// First chip is always "All" (selectedId == null).
/// An extra "Sin categoría" chip filters products with no category.
class CategoryChipBar extends StatelessWidget {
  const CategoryChipBar({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final List<Category> categories;

  /// null = "All", empty string = "Sin categoría", otherwise category ID.
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  /// Sentinel value meaning "products with no category".
  static const uncategorized = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          // "All" chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Todos'),
              selected: selectedId == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          // One chip per category
          ...categories.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat.name),
                  selected: selectedId == cat.id,
                  onSelected: (_) => onSelected(cat.id),
                  avatar: CircleAvatar(
                    backgroundColor: Color(cat.color),
                    radius: 8,
                  ),
                  selectedColor: Color(cat.color).withValues(alpha: 0.25),
                ),
              )),
          // "Sin categoría" chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Sin categoría'),
              selected: selectedId == uncategorized,
              onSelected: (_) => onSelected(uncategorized),
              avatar: Icon(
                Icons.label_off_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
