import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_catalog/src/domain/usecases/get_complements_use_case.dart';
import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/bloc/cart_state.dart';
import 'package:feature_pos/src/presentation/widgets/adhoc_item_sheet.dart';
import 'package:feature_pos/src/presentation/widgets/cart_panel.dart';
import 'package:feature_pos/src/presentation/widgets/category_chip_bar.dart';
import 'package:feature_pos/src/presentation/widgets/category_grid.dart';
import 'package:feature_pos/src/presentation/widgets/category_side_rail.dart';
import 'package:feature_pos/src/presentation/widgets/complement_selection_sheet.dart';
import 'package:feature_pos/src/presentation/widgets/product_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Main POS screen.
///
/// Wide layout (≥ 600dp): 3-column — sidebar (flex:2) / products (flex:5) /
/// cart (flex:3). Sidebar replaces chip bar; category grid home-screen is
/// unused in wide layout.
///
/// Narrow layout (< 600dp): original chip bar + category/product grid.
class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  String? _selectedCategoryId;

  /// Prevents double-scheduling on multiple wide-layout rebuilds.
  bool _wideInitialized = false;

  /// Cached complements per category to avoid redundant lookups.
  final Map<String, List<Complement>> _complementsByCategory = {};

  Future<void> _loadComplements(String categoryId) async {
    final useCase = GetIt.instance<GetComplementsUseCase>();
    final result = await useCase(GetComplementsParams(categoryId: categoryId));
    result.fold(
      (_) {},
      (complements) {
        if (mounted) {
          setState(() {
            _complementsByCategory[categoryId] = complements;
          });
        }
      },
    );
  }

  Future<void> _addAdHocItem(BuildContext context) async {
    final result = await AdHocItemSheet.show(context);
    if (result != null && context.mounted) {
      context.read<CartBloc>().add(CartAdHocItemAdded(
            name: result.name,
            price: Money.fromTrusted(result.price),
            ivaType: result.ivaType,
          ));
    }
  }

  void _onCategorySelected(String? id) {
    setState(() => _selectedCategoryId = id);

    if (id == null) return; // narrow layout home

    if (id == CategoryChipBar.all ||
        id == CategorySideRail.all ||
        id == CategoryChipBar.uncategorized ||
        id == CategorySideRail.uncategorized) {
      context.read<ProductBloc>().add(const ProductsLoadRequested());
    } else {
      context
          .read<ProductBloc>()
          .add(ProductsLoadRequested(categoryId: id));
    }
  }

  bool get _isCategoryView => _selectedCategoryId == null;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return _buildWideLayout();
        }
        return _buildNarrowLayout();
      },
    );
  }

  // ── Wide layout (tablet / desktop) ─────────────────────────────────────────

  Widget _buildWideLayout() {
    // Auto-load all products on first wide render.
    if (!_wideInitialized || _selectedCategoryId == null) {
      _wideInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onCategorySelected(CategorySideRail.all);
      });
    }

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              final categories = state.status == CategoryStatus.success
                  ? state.categories
                  : <Category>[];
              return CategorySideRail(
                categories: categories,
                selectedId:
                    _selectedCategoryId ?? CategorySideRail.all,
                onSelected: _onCategorySelected,
              );
            },
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 5,
          // Show nothing until the post-frame auto-select fires.
          child: _selectedCategoryId == null
              ? const SizedBox.shrink()
              : _buildProductGrid(showBack: false),
        ),
        const VerticalDivider(width: 1),
        const Expanded(flex: 3, child: CartPanel()),
      ],
    );
  }

  // ── Narrow layout (phone) ──────────────────────────────────────────────────

  Widget _buildNarrowLayout() {
    return Stack(
      children: [
        Column(
          children: [
            BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                final categories =
                    state.status == CategoryStatus.success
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
            Expanded(
              child: _isCategoryView
                  ? _buildCategoryGrid()
                  : _buildProductGrid(),
            ),
          ],
        ),
        const Positioned(
          bottom: 16,
          right: 16,
          child: _CartFab(),
        ),
      ],
    );
  }

  // ── Shared sub-builders ────────────────────────────────────────────────────

  Widget _buildCategoryGrid() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        final categories = state.status == CategoryStatus.success
            ? state.categories
            : <Category>[];
        return CategoryGrid(
          categories: categories,
          onCategoryTap: (cat) => _onCategorySelected(cat.id),
          onUncategorizedTap: () =>
              _onCategorySelected(CategoryChipBar.uncategorized),
          onAllTap: () => _onCategorySelected(CategoryChipBar.all),
        );
      },
    );
  }

  /// [showBack] — whether to show the back-to-categories row.
  /// False in wide layout (sidebar provides navigation).
  Widget _buildProductGrid({bool showBack = true}) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        final categories =
            catState.status == CategoryStatus.success
                ? catState.categories
                : <Category>[];
        return BlocBuilder<ProductBloc, ProductState>(
          builder: (context, prodState) {
            if (prodState.isLoading && prodState.products.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (prodState.hasFailure && prodState.products.isEmpty) {
              return Center(child: Text(prodState.failure!.message));
            }
            final allProducts = prodState.products;

            // Global empty: no products at all in the database.
            if (allProducts.isEmpty && prodState.status == ProductStatus.success) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.posNoProductsGlobal,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => GoRouter.of(context).go('/catalog'),
                      icon: const Icon(Icons.storefront),
                      label: Text(context.l10n.posGoToCatalog),
                    ),
                  ],
                ),
              );
            }

            final products =
                _selectedCategoryId == CategoryChipBar.uncategorized ||
                        _selectedCategoryId ==
                            CategorySideRail.uncategorized
                    ? allProducts
                        .where((p) => p.categoryId == null)
                        .toList()
                    : allProducts;

            return Column(
              children: [
                if (showBack &&
                    _selectedCategoryId != CategoryChipBar.all &&
                    _selectedCategoryId != CategorySideRail.all &&
                    _selectedCategoryId !=
                        CategoryChipBar.uncategorized &&
                    _selectedCategoryId !=
                        CategorySideRail.uncategorized)
                  _BackToCategories(
                    onTap: () => _onCategorySelected(null),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _addAdHocItem(context),
                      icon: const Icon(Icons.edit_note),
                      label: Text(context.l10n.posAdHocTitle),
                    ),
                  ),
                ),
                Expanded(
                  child: ProductGrid(
                    products: products,
                    categories: categories,
                    onProductTap: (product) async {
                      final categoryId = product.categoryId;
                      if (categoryId != null) {
                        if (!_complementsByCategory
                            .containsKey(categoryId)) {
                          await _loadComplements(categoryId);
                        }
                        final complements =
                            _complementsByCategory[categoryId] ?? [];
                        if (complements.isNotEmpty && context.mounted) {
                          final selected =
                              await ComplementSelectionSheet.show(
                            context: context,
                            product: product,
                            complements: complements,
                          );
                          if (!context.mounted) return;
                          if (selected == null) return; // dismissed

                          if (selected.isEmpty) {
                            // "Sin extras" — always new group
                            context.read<CartBloc>().add(
                                  CartProductWithComplementsAdded(
                                    product: product,
                                    complements: const [],
                                  ),
                                );
                          } else {
                            context.read<CartBloc>().add(
                                  CartProductWithComplementsAdded(
                                    product: product,
                                    complements: selected,
                                  ),
                                );
                          }
                          return;
                        }
                      }
                      // No complements — normal add (deduplicate/increment)
                      if (context.mounted) {
                        context
                            .read<CartBloc>()
                            .add(CartProductAdded(product: product));
                      }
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

/// Floating action button shown in the narrow layout.
///
/// Displays item count + running total, hidden when cart is empty.
/// Tapping opens [CartPanel] in a modal bottom sheet. The sheet auto-closes
/// when [CartState.showPaymentSheet] becomes true so the payment sheet
/// (handled by the route-level BlocListener in app_router.dart) can open
/// without stacking on top of the cart sheet.
class _CartFab extends StatelessWidget {
  const _CartFab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state.isEmpty) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () => _openCart(context),
          icon: const Icon(Icons.shopping_cart),
          label: Text(
            '${state.totalItems}  ·  €${state.total.toFixedString()}',
          ),
        );
      },
    );
  }

  void _openCart(BuildContext context) {
    final cartBloc = context.read<CartBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => BlocProvider.value(
        value: cartBloc,
        child: BlocListener<CartBloc, CartState>(
          listenWhen: (prev, curr) =>
              curr.showPaymentSheet && !prev.showPaymentSheet,
          listener: (ctx, _) => Navigator.of(ctx).pop(),
          child: SizedBox(
            height: MediaQuery.of(sheetCtx).size.height * 0.65,
            child: const CartPanel(),
          ),
        ),
      ),
    );
  }
}

class _BackToCategories extends StatelessWidget {
  const _BackToCategories({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.arrow_back, size: 18,
                color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              context.l10n.posBackToCategories,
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
