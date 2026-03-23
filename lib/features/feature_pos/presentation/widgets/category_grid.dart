import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';

/// Grid of tappable category cards for the POS home view.
///
/// Same visual style as product cards. Tapping opens that category's
/// products.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    required this.categories,
    required this.onCategoryTap,
    required this.onUncategorizedTap,
    super.key,
  });

  final List<Category> categories;
  final ValueChanged<Category> onCategoryTap;
  final VoidCallback onUncategorizedTap;

  @override
  Widget build(BuildContext context) {
    // +1 for the "Sin categoría" card at the end.
    final totalCount = categories.length + 1;

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemCount: totalCount,
      itemBuilder: (context, index) {
        if (index < categories.length) {
          final category = categories[index];
          return _PosCategoryCard(
            category: category,
            onTap: () => onCategoryTap(category),
          );
        }
        // Last card: "Sin categoría"
        return _UncategorizedCard(onTap: onUncategorizedTap);
      },
    );
  }
}

class _PosCategoryCard extends StatelessWidget {
  const _PosCategoryCard({
    required this.category,
    required this.onTap,
  });

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(category.color);
    final onColor =
        color.computeLuminance() > 0.4 ? Colors.black87 : Colors.white;

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              category.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: onColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

class _UncategorizedCard extends StatelessWidget {
  const _UncategorizedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.label_off_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sin categoría',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
