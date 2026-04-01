import 'package:flutter/material.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Vertical category navigation rail for the POS wide layout (≥ 600dp).
///
/// "Todos" is pinned at top, "Sin categoría" at bottom.
/// User categories scroll in between.
///
/// Uses the same sentinel strings as CategoryChipBar so PosPage
/// state is shared between narrow and wide layouts.
class CategorySideRail extends StatelessWidget {
  const CategorySideRail({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final List<Category> categories;

  /// The currently selected sentinel or category id. Never null.
  ///
  /// [PosPage] holds `String? _selectedCategoryId` where `null` means
  /// "category grid home view" (narrow layout only). In the wide layout,
  /// map `null` to [all] before passing to this widget.
  final String selectedId;

  final ValueChanged<String> onSelected;

  /// All-products sentinel — matches CategoryChipBar.all.
  static const all = '__all__';

  /// Uncategorized sentinel — matches CategoryChipBar.uncategorized.
  static const uncategorized = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SideRailItem(
          label: context.l10n.categoryAll,
          icon: Icons.apps,
          isSelected: selectedId == all,
          onTap: () => onSelected(all),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: categories.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final cat = categories[i];
              return _SideRailItem(
                label: cat.name.value,
                dotColor: Color(cat.color),
                isSelected: selectedId == cat.id,
                onTap: () => onSelected(cat.id),
              );
            },
          ),
        ),
        const Divider(height: 1),
        _SideRailItem(
          label: context.l10n.categoryNone,
          icon: Icons.label_off_outlined,
          isSelected: selectedId == uncategorized,
          onTap: () => onSelected(uncategorized),
        ),
      ],
    );
  }
}

class _SideRailItem extends StatelessWidget {
  const _SideRailItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.dotColor,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: isSelected ? cs.primaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              if (icon != null)
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? cs.onPrimaryContainer
                      : cs.onSurfaceVariant,
                )
              else
                CircleAvatar(
                  radius: 6,
                  backgroundColor: dotColor ?? cs.outline,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected ? cs.onPrimaryContainer : cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
