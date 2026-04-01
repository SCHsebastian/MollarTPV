import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Grid of tappable product cards for the POS screen.
///
/// Each card shows the product name, price, and category color.
/// Tapping a card calls [onProductTap] to add it to the cart.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    required this.products,
    required this.categories,
    required this.onProductTap,
    super.key,
  });

  final List<Product> products;
  final List<Category> categories;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          context.l10n.posNoProducts,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;

        if (isNarrow) {
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final product = products[index];
              final category = categories
                  .where((c) => c.id == product.categoryId)
                  .firstOrNull;
              final catColor =
                  category != null ? Color(category.color) : Colors.grey;

              return _PosProductListTile(
                product: product,
                categoryColor: catColor,
                onTap: () => onProductTap(product),
              );
            },
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            final category = categories
                .where((c) => c.id == product.categoryId)
                .firstOrNull;
            final catColor =
                category != null ? Color(category.color) : Colors.grey;

            return _PosProductCard(
              product: product,
              categoryColor: catColor,
              onTap: () => onProductTap(product),
            );
          },
        );
      },
    );
  }
}

/// Compact horizontal card for narrow (< 600dp) layouts.
class _PosProductListTile extends StatelessWidget {
  const _PosProductListTile({
    required this.product,
    required this.categoryColor,
    required this.onTap,
  });

  final Product product;
  final Color categoryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final hasImage = product.imagePath != null &&
        File(product.imagePath!).existsSync();

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(width: 4, color: categoryColor),
            ),
          ),
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                if (hasImage)
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.file(
                      File(product.imagePath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    product.name.value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '€${product.pvp.toFixedString()}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PosProductCard extends StatelessWidget {
  const _PosProductCard({
    required this.product,
    required this.categoryColor,
    required this.onTap,
  });

  final Product product;
  final Color categoryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final hasImage = product.imagePath != null &&
        File(product.imagePath!).existsSync();

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(width: 4, color: categoryColor),
            ),
          ),
          child: Column(
            children: [
              if (hasImage)
                Expanded(
                  flex: 3,
                  child: Ink.image(
                    image: FileImage(File(product.imagePath!)),
                    fit: BoxFit.cover,
                  ),
                ),
              Expanded(
                flex: hasImage ? 2 : 3,
                child: Padding(
                  padding: EdgeInsets.all(hasImage ? 4 : 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        product.name.value,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '€${product.pvp.toFixedString()}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
