# MVP Polish: Empty States, Delete Confirmations & Success Snackbars

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Improve UX for tester readiness by adding helpful empty states on the POS screen, confirmation dialogs before destructive cart actions, and success snackbars after CRUD operations in catalog and client features.

**Architecture:** Pure presentation-layer changes. BLoC states get a `lastAction` field to signal completed CRUD operations. BlocListeners in pages react to show snackbars. New l10n strings for all user-facing text.

**Tech Stack:** Flutter, flutter_bloc, go_router, mollar_l10n (CSV → ARB pipeline)

---

## Task 1: Add l10n strings for all new user-facing text

**Files:**
- Modify: `core/mollar_l10n/l10n/strings.csv`

- [ ] **Step 1: Add new l10n keys to strings.csv**

Append these rows to the end of `core/mollar_l10n/l10n/strings.csv`:

```csv
posNoProductsGlobal,"No hay productos aún. Ve al Catálogo para crear tu primero.","No products yet. Go to Catalog to create your first one.","No hi ha productes encara. Ves al Catàleg per crear el primer."
posGoToCatalog,Ir al catálogo,Go to Catalog,Anar al catàleg
posConfirmClearOrder,¿Limpiar todos los productos del pedido?,Clear all items from this order?,Netejar tots els productes de la comanda?
posConfirmDeleteOrder,¿Eliminar este pedido y todos sus productos?,Delete this order and all its items?,Eliminar aquesta comanda i tots els seus productes?
confirm,Confirmar,Confirm,Confirmar
catalogCategoryCreated,Categoría creada,Category created,Categoria creada
catalogCategoryUpdated,Categoría actualizada,Category updated,Categoria actualitzada
catalogCategoryDeleted,Categoría eliminada,Category deleted,Categoria eliminada
catalogProductCreated,Producto creado,Product created,Producte creat
catalogProductUpdated,Producto actualizado,Product updated,Producte actualitzat
catalogProductDeleted,Producto eliminado,Product deleted,Producte eliminat
clientCreated,Cliente creado,Client created,Client creat
clientUpdated,Cliente actualizado,Client updated,Client actualitzat
clientDeleted,Cliente eliminado,Client deleted,Client eliminat
```

- [ ] **Step 2: Regenerate l10n**

Run:
```bash
melos run l10n
```

Expected: ARB files regenerated, `AppLocalizations` updated with new getters.

- [ ] **Step 3: Verify new keys compile**

Run:
```bash
cd core/mollar_l10n && dart analyze
```

Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add core/mollar_l10n/
git commit -m "l10n: add strings for empty states, confirmations, and success snackbars"
```

---

## Task 2: Improve POS empty state when no products exist globally

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/pages/pos_page.dart:199-302`
- Modify: `features/feature_pos/lib/src/presentation/widgets/product_grid.dart:24-34`

The current `ProductGrid` shows "No products in this category" for all empty cases. When the user has zero products globally (fresh install without seed data), this message is misleading. We'll handle the "no products at all" case in `pos_page.dart` *before* delegating to `ProductGrid`, showing a helpful message + "Go to Catalog" button.

- [ ] **Step 1: Add a global-empty guard in `_buildProductGrid` in pos_page.dart**

In `features/feature_pos/lib/src/presentation/pages/pos_page.dart`, inside the `_buildProductGrid` method, after the loading/error checks and before building the `Column`, add a check: if `allProducts.isEmpty` and the state is success (not loading), show a centered empty state widget with an icon, the `posNoProductsGlobal` message, and an `OutlinedButton` labeled `posGoToCatalog` that navigates to `/catalog`.

Replace the existing product grid section (lines ~216-302) with logic that checks `allProducts.isEmpty && prodState.status == ProductStatus.success`:

```dart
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
          if (allProducts.isEmpty &&
              prodState.status == ProductStatus.success) {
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
                        if (selected == null) return;

                        if (selected.isEmpty) {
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
```

- [ ] **Step 2: Run the POS tests**

Run:
```bash
cd features/feature_pos && flutter test
```

Expected: All 14 tests pass.

- [ ] **Step 3: Commit**

```bash
git add features/feature_pos/
git commit -m "feat(pos): show helpful empty state when no products exist globally"
```

---

## Task 3: Add confirmation dialogs for cart clear and order delete

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/widgets/cart_panel.dart:87-109`

Currently, clearing the cart and deleting an order happen immediately on tap with no confirmation. Add a confirmation dialog before each.

- [ ] **Step 1: Extract a `_confirmAction` helper and wire it to cart clear + order delete**

In `cart_panel.dart`, add a top-level helper function (near the existing `_navigateToClientPicker`):

```dart
Future<bool?> _confirmCartAction(
  BuildContext context, {
  required String message,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(context.l10n.confirm),
        ),
      ],
    ),
  );
}
```

- [ ] **Step 2: Wire the delete-order button to use the confirmation dialog**

Replace the delete-order `IconButton` `onPressed` (lines 88-98 in cart_panel.dart):

```dart
if (state.orders.length > 1)
  IconButton(
    onPressed: () async {
      final confirmed = await _confirmCartAction(
        context,
        message: context.l10n.posConfirmDeleteOrder,
      );
      if ((confirmed ?? false) && context.mounted) {
        context.read<CartBloc>().add(CartOrderDeleted(
              orderId: state.activeOrderId,
            ));
      }
    },
    icon: const Icon(Icons.close),
    tooltip: context.l10n.posDeleteOrder,
    iconSize: 20,
    visualDensity: VisualDensity.compact,
  )
```

- [ ] **Step 3: Wire the clear-order button to use the confirmation dialog**

Replace the clear-order `IconButton` `onPressed` (lines 100-109):

```dart
else if (!state.isEmpty)
  IconButton(
    onPressed: () async {
      final confirmed = await _confirmCartAction(
        context,
        message: context.l10n.posConfirmClearOrder,
      );
      if ((confirmed ?? false) && context.mounted) {
        context.read<CartBloc>().add(const CartCleared());
      }
    },
    icon: const Icon(Icons.delete_outline),
    tooltip: context.l10n.posClearOrder,
    iconSize: 20,
    visualDensity: VisualDensity.compact,
  ),
```

- [ ] **Step 4: Run POS tests**

Run:
```bash
cd features/feature_pos && flutter test
```

Expected: All tests pass (existing tests don't interact with the confirm dialogs).

- [ ] **Step 5: Commit**

```bash
git add features/feature_pos/
git commit -m "feat(pos): add confirmation dialogs before clearing/deleting cart orders"
```

---

## Task 4: Add `lastAction` to CategoryState and show snackbar

**Files:**
- Modify: `features/feature_catalog/lib/src/presentation/bloc/category_state.dart`
- Modify: `features/feature_catalog/lib/src/presentation/bloc/category_bloc.dart`
- Modify: `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart`

- [ ] **Step 1: Add `CatalogAction` enum and `lastAction` field to CategoryState**

In `features/feature_catalog/lib/src/presentation/bloc/category_state.dart`, add the enum before the class and extend the state:

```dart
import 'package:equatable/equatable.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum CategoryStatus { initial, loading, success, failure }

enum CatalogAction { created, updated, deleted }

class CategoryState extends Equatable {
  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.failure,
    this.lastAction,
  });

  final CategoryStatus status;
  final List<Category> categories;
  final Failure? failure;
  final CatalogAction? lastAction;

  bool get isLoading => status == CategoryStatus.loading;
  bool get hasFailure => status == CategoryStatus.failure && failure != null;

  CategoryState copyWith({
    CategoryStatus? status,
    List<Category>? categories,
    Failure? Function()? failure,
    CatalogAction? Function()? lastAction,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      failure: failure != null ? failure() : this.failure,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
    );
  }

  @override
  List<Object?> get props => [status, categories, failure, lastAction];
}
```

- [ ] **Step 2: Set `lastAction` in CategoryBloc CUD handlers**

In `features/feature_catalog/lib/src/presentation/bloc/category_bloc.dart`:

In `_onLoad`, clear lastAction:
```dart
emit(state.copyWith(
  status: CategoryStatus.loading,
  lastAction: () => null,
));
```

In `_onCreate` success path, set `lastAction: () => CatalogAction.created`:
```dart
(categories) => emit(
  state.copyWith(
    status: CategoryStatus.success,
    categories: categories,
    failure: () => null,
    lastAction: () => CatalogAction.created,
  ),
),
```

In `_onUpdate` success path, set `lastAction: () => CatalogAction.updated`:
```dart
(categories) => emit(
  state.copyWith(
    status: CategoryStatus.success,
    categories: categories,
    failure: () => null,
    lastAction: () => CatalogAction.updated,
  ),
),
```

In `_onDelete` success path, set `lastAction: () => CatalogAction.deleted`:
```dart
(categories) => emit(
  state.copyWith(
    status: CategoryStatus.success,
    categories: categories,
    failure: () => null,
    lastAction: () => CatalogAction.deleted,
  ),
),
```

- [ ] **Step 3: Add BlocListener for category snackbar in catalog_page.dart**

In `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart`, wrap the existing `BlocListener<CategoryBloc, CategoryState>` (at the top of `_CatalogPageState.build`) with a `MultiBlocListener` or add a second `BlocListener`. The simplest approach: change the existing `BlocListener` to a `MultiBlocListener`:

Replace the existing `BlocListener<CategoryBloc, CategoryState>` (around line 54) with:

```dart
MultiBlocListener(
  listeners: [
    BlocListener<CategoryBloc, CategoryState>(
      // Existing: refresh products when categories change after delete.
      listenWhen: (previous, current) =>
          previous.isLoading && current.status == CategoryStatus.success,
      listener: (context, state) {
        context.read<ProductBloc>().add(const ProductsRefreshRequested());
      },
    ),
    BlocListener<CategoryBloc, CategoryState>(
      listenWhen: (prev, curr) =>
          curr.lastAction != null && prev.lastAction == null,
      listener: (context, state) {
        final l10n = context.l10n;
        final message = switch (state.lastAction!) {
          CatalogAction.created => l10n.catalogCategoryCreated,
          CatalogAction.updated => l10n.catalogCategoryUpdated,
          CatalogAction.deleted => l10n.catalogCategoryDeleted,
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
    ),
  ],
  child: Scaffold(
    // ... rest of the existing build method
  ),
)
```

- [ ] **Step 4: Run catalog tests**

Run:
```bash
cd features/feature_catalog && flutter test
```

Expected: All tests pass (BLoC tests may need `lastAction` in expected states).

- [ ] **Step 5: Fix any failing BLoC tests by adding `lastAction` to expected states**

If category_bloc_test expectations fail because states now include `lastAction`, update the expected states to include `lastAction: CatalogAction.created` (or `.updated` / `.deleted`) in the corresponding assertions.

- [ ] **Step 6: Commit**

```bash
git add features/feature_catalog/
git commit -m "feat(catalog): show snackbar after category create/update/delete"
```

---

## Task 5: Add `lastAction` to ProductState and show snackbar

**Files:**
- Modify: `features/feature_catalog/lib/src/presentation/bloc/product_state.dart`
- Modify: `features/feature_catalog/lib/src/presentation/bloc/product_bloc.dart`
- Modify: `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart`

Same pattern as Task 4, but for products.

- [ ] **Step 1: Add `lastAction` field to ProductState**

In `features/feature_catalog/lib/src/presentation/bloc/product_state.dart`:

```dart
import 'package:equatable/equatable.dart';
import 'package:feature_catalog/src/presentation/bloc/category_state.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ProductStatus { initial, loading, success, failure }

class ProductState extends Equatable {
  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.failure,
    this.lastAction,
  });

  final ProductStatus status;
  final List<Product> products;
  final Failure? failure;
  final CatalogAction? lastAction;

  bool get isLoading => status == ProductStatus.loading;
  bool get hasFailure => status == ProductStatus.failure && failure != null;

  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    Failure? Function()? failure,
    CatalogAction? Function()? lastAction,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      failure: failure != null ? failure() : this.failure,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
    );
  }

  @override
  List<Object?> get props => [status, products, failure, lastAction];
}
```

Note: `CatalogAction` is reused from `category_state.dart` — import it.

- [ ] **Step 2: Set `lastAction` in ProductBloc CUD handlers**

In `features/feature_catalog/lib/src/presentation/bloc/product_bloc.dart`:

Same pattern as CategoryBloc:
- `_onLoad` / `_onRefresh`: clear `lastAction: () => null`
- `_onCreate` success: `lastAction: () => CatalogAction.created`
- `_onUpdate` success: `lastAction: () => CatalogAction.updated`
- `_onDelete` success: `lastAction: () => CatalogAction.deleted`

Read the file first to find exact handler names and line numbers.

- [ ] **Step 3: Add BlocListener for product snackbar in _ProductsTab**

In `catalog_page.dart`, wrap the `_ProductsTab` build method's content with a `BlocListener<ProductBloc, ProductState>`:

```dart
@override
Widget build(BuildContext context) {
  return BlocListener<ProductBloc, ProductState>(
    listenWhen: (prev, curr) =>
        curr.lastAction != null && prev.lastAction == null,
    listener: (context, state) {
      final l10n = context.l10n;
      final message = switch (state.lastAction!) {
        CatalogAction.created => l10n.catalogProductCreated,
        CatalogAction.updated => l10n.catalogProductUpdated,
        CatalogAction.deleted => l10n.catalogProductDeleted,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    },
    child: BlocBuilder<ProductBloc, ProductState>(
      // ... existing builder code
    ),
  );
}
```

- [ ] **Step 4: Run catalog tests**

Run:
```bash
cd features/feature_catalog && flutter test
```

Expected: All pass. Fix expected states if needed.

- [ ] **Step 5: Commit**

```bash
git add features/feature_catalog/
git commit -m "feat(catalog): show snackbar after product create/update/delete"
```

---

## Task 6: Add `lastAction` to ClientState and show snackbar

**Files:**
- Modify: `features/feature_client/lib/src/presentation/bloc/client_state.dart`
- Modify: `features/feature_client/lib/src/presentation/bloc/client_bloc.dart`
- Modify: `features/feature_client/lib/src/presentation/pages/client_list_page.dart`

- [ ] **Step 1: Add `ClientAction` enum and `lastAction` to ClientState**

In `features/feature_client/lib/src/presentation/bloc/client_state.dart`:

```dart
import 'package:equatable/equatable.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ClientStatus { initial, loading, success, failure }

enum ClientAction { created, updated, deleted }

class ClientState extends Equatable {
  const ClientState({
    this.status = ClientStatus.initial,
    this.clients = const [],
    this.failure,
    this.lastAction,
  });

  final ClientStatus status;
  final List<Client> clients;
  final Failure? failure;
  final ClientAction? lastAction;

  bool get isLoading => status == ClientStatus.loading;
  bool get hasFailure => status == ClientStatus.failure && failure != null;

  ClientState copyWith({
    ClientStatus? status,
    List<Client>? clients,
    Failure? Function()? failure,
    ClientAction? Function()? lastAction,
  }) {
    return ClientState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      failure: failure != null ? failure() : this.failure,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
    );
  }

  @override
  List<Object?> get props => [status, clients, failure, lastAction];
}
```

- [ ] **Step 2: Set `lastAction` in ClientBloc delete handler**

In `features/feature_client/lib/src/presentation/bloc/client_bloc.dart`:

- `_onLoad` and `_onSearch`: clear `lastAction: () => null`
- `_onDelete` success: `lastAction: () => ClientAction.deleted`

Note: Client create/update happens via `ClientFormCubit`, not `ClientBloc`. The form cubit calls use cases directly, then the parent page reloads via `ClientsLoadRequested`. For create/update snackbars, we need a different approach — see Step 4.

- [ ] **Step 3: Add BlocListener for client delete snackbar in client_list_page.dart**

In `features/feature_client/lib/src/presentation/pages/client_list_page.dart`, wrap the `Scaffold` with a `BlocListener`:

```dart
return BlocListener<ClientBloc, ClientState>(
  listenWhen: (prev, curr) =>
      curr.lastAction != null && prev.lastAction == null,
  listener: (context, state) {
    final message = switch (state.lastAction!) {
      ClientAction.created => context.l10n.clientCreated,
      ClientAction.updated => context.l10n.clientUpdated,
      ClientAction.deleted => context.l10n.clientDeleted,
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  },
  child: Scaffold(
    // ... existing scaffold content
  ),
);
```

- [ ] **Step 4: Show create/update snackbar after client form dialog closes**

Since client create/update goes through `ClientFormCubit` (not `ClientBloc`), the simplest approach is to return a result from the dialog. In `_showClientDialog` in `client_list_page.dart`:

```dart
Future<void> _showClientDialog(Client? client) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) {
        final cubit = GetIt.instance<ClientFormCubit>();
        if (client != null) cubit.initialize(client);
        return cubit;
      },
      child: const ClientFormDialog(),
    ),
  );
  if (mounted) {
    if (saved ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            client != null
                ? context.l10n.clientUpdated
                : context.l10n.clientCreated,
          ),
        ),
      );
    }
    context.read<ClientBloc>().add(const ClientsLoadRequested());
  }
}
```

Then in `ClientFormDialog`, the `BlocListener` that closes the dialog on success should pop with `true`:

```dart
// In client_form_dialog.dart, find the BlocListener that pops on success:
Navigator.of(context).pop(true);  // was: Navigator.of(context).pop()
```

Read `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart` to find the exact line.

- [ ] **Step 5: Run client tests**

Run:
```bash
cd features/feature_client && flutter test
```

Expected: All pass.

- [ ] **Step 6: Commit**

```bash
git add features/feature_client/
git commit -m "feat(client): show snackbar after client create/update/delete"
```

---

## Task 7: Run full test suite and static analysis

**Files:** None (verification only)

- [ ] **Step 1: Run static analysis**

Run:
```bash
melos run analyze
```

Expected: No errors.

- [ ] **Step 2: Run all tests**

Run:
```bash
melos run test
```

Expected: All 84+ tests pass.

- [ ] **Step 3: Fix any failures**

If tests fail due to the new `lastAction` fields, update expected states in test assertions.

- [ ] **Step 4: Final commit if fixes were needed**

```bash
git add .
git commit -m "fix: update test expectations for lastAction state fields"
```
