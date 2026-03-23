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
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/product_grid.dart';

/// Main POS screen: left panel (categories + products), right panel (cart).
class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  /// null = all, '' = uncategorized, 'id' = specific category.
  String? _selectedCategoryId;

  void _onCategorySelected(String? id) {
    setState(() => _selectedCategoryId = id);

    // '' means uncategorized: we fetch all and filter client-side.
    // null means all: fetch all.
    // Otherwise fetch by category.
    if (id == CategoryChipBar.uncategorized) {
      context.read<ProductBloc>().add(const ProductsLoadRequested());
    } else {
      context.read<ProductBloc>().add(ProductsLoadRequested(categoryId: id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left panel: categories + products (flex 3)
        Expanded(
          flex: 3,
          child: Column(
            children: [
              // Category chip bar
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
              // Product grid
              Expanded(
                child: BlocBuilder<CategoryBloc, CategoryState>(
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

                        // Client-side filter for "uncategorized"
                        final products =
                            _selectedCategoryId == CategoryChipBar.uncategorized
                                ? allProducts
                                    .where((p) => p.categoryId == null)
                                    .toList()
                                : allProducts;

                        return ProductGrid(
                          products: products,
                          categories: categories,
                          onProductTap: (product) {
                            context
                                .read<CartBloc>()
                                .add(CartProductAdded(product: product));
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Divider between panels
        const VerticalDivider(width: 1),
        // Right panel: cart (flex 2)
        const Expanded(
          flex: 2,
          child: CartPanel(),
        ),
      ],
    );
  }
}
