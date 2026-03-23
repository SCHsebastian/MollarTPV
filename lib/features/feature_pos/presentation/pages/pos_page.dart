import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_state.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_state.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_event.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/cart_panel.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/category_chip_bar.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/category_grid.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/product_grid.dart';

/// Main POS screen: left panel (categories/products), right panel (cart).
///
/// Selection states:
/// - `null`  → category grid (home)
/// - `__all__` → all products flat
/// - `''`    → uncategorized products
/// - category ID → products in that category
class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  String? _selectedCategoryId;

  void _onCategorySelected(String? id) {
    setState(() => _selectedCategoryId = id);

    // Load products for the appropriate filter.
    if (id == null) {
      // Category grid — no products needed yet.
      return;
    }
    if (id == CategoryChipBar.all ||
        id == CategoryChipBar.uncategorized) {
      context
          .read<ProductBloc>()
          .add(const ProductsLoadRequested());
    } else {
      context
          .read<ProductBloc>()
          .add(ProductsLoadRequested(categoryId: id));
    }
  }

  /// Whether we're showing the category grid (home view).
  bool get _isCategoryView => _selectedCategoryId == null;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left panel (flex 3)
        Expanded(
          flex: 3,
          child: Column(
            children: [
              // Chip bar
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  final categories = state is CategorySuccess
                      ? state.categories
                      : <Category>[];
                  return CategoryChipBar(
                    categories: categories,
                    selectedId: _selectedCategoryId,
                    onSelected: _onCategorySelected,
                  );
                },
              ),
              const Divider(height: 1),
              // Content area
              Expanded(
                child: _isCategoryView
                    ? _buildCategoryGrid()
                    : _buildProductGrid(),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        // Right panel: cart (flex 2)
        const Expanded(flex: 2, child: CartPanel()),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        final categories = state is CategorySuccess
            ? state.categories
            : <Category>[];
        return CategoryGrid(
          categories: categories,
          onCategoryTap: (cat) => _onCategorySelected(cat.id),
          onUncategorizedTap: () =>
              _onCategorySelected(CategoryChipBar.uncategorized),
          onAllTap: () =>
              _onCategorySelected(CategoryChipBar.all),
        );
      },
    );
  }

  Widget _buildProductGrid() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        final categories = catState is CategorySuccess
            ? catState.categories
            : <Category>[];
        return BlocBuilder<ProductBloc, ProductState>(
          builder: (context, prodState) {
            if (prodState is ProductLoading ||
                prodState is ProductInitial) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            if (prodState is ProductError) {
              return Center(child: Text(prodState.message));
            }
            final allProducts =
                (prodState as ProductSuccess).products;

            // Client-side filter for "uncategorized".
            final products = _selectedCategoryId ==
                    CategoryChipBar.uncategorized
                ? allProducts
                    .where((p) => p.categoryId == null)
                    .toList()
                : allProducts;

            return Column(
              children: [
                // Back row (only when viewing a specific category)
                if (_selectedCategoryId != CategoryChipBar.all &&
                    _selectedCategoryId !=
                        CategoryChipBar.uncategorized)
                  _BackToCategories(
                    onTap: () => _onCategorySelected(null),
                  ),
                Expanded(
                  child: ProductGrid(
                    products: products,
                    categories: categories,
                    onProductTap: (product) {
                      context
                          .read<CartBloc>()
                          .add(CartProductAdded(product: product));
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Small back-arrow row to return to the category grid.
class _BackToCategories extends StatelessWidget {
  const _BackToCategories({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        child: Row(
          children: [
            Icon(
              Icons.arrow_back,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Text(
              'Back to categories',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
