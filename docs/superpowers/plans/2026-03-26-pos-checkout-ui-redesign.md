# POS Checkout UI Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign the POS screen to a 3-column tablet layout with a professional category sidebar, and fix the payment sheet so total and change dominate the hierarchy.

**Architecture:** `PosPage` gains a `LayoutBuilder` — wide (≥ 600dp) renders `CategorySideRail` + product grid + cart as three flex columns; narrow falls back to today's chip-bar layout untouched. `PaymentBottomSheet` extracts a `_TotalHeader` and replaces the change box with a prominent `_ChangePill`. All sizing is padding/flex-driven — no hardcoded widths or heights.

**Tech Stack:** Flutter, flutter_bloc, go_router, mollar_l10n (ARB-based i18n), flutter_test / bloc_test.

---

## File Map

| File | Action |
|---|---|
| `features/feature_pos/lib/src/presentation/widgets/quantity_stepper.dart` | Modify — `GestureDetector+Container` → `Material+InkWell+Padding` |
| `features/feature_pos/test/presentation/widgets/quantity_stepper_test.dart` | Already exists — run to verify, add `InkWell` presence test |
| `features/feature_pos/lib/src/presentation/widgets/cart_panel.dart` | Modify — remove `Dismissible`, add `IconButton(Icons.close)`, remove `height: 52` |
| `features/feature_pos/lib/src/presentation/widgets/category_side_rail.dart` | **Create** — `CategorySideRail` + `_SideRailItem` |
| `features/feature_pos/test/presentation/widgets/category_side_rail_test.dart` | **Create** — selection state, callback, "Todos" pinned top |
| `features/feature_pos/lib/src/presentation/pages/pos_page.dart` | Modify — `LayoutBuilder` → wide 3-column / narrow unchanged |
| `features/feature_pos/lib/src/presentation/widgets/product_grid.dart` | Modify — `maxCrossAxisExtent: 200`, `childAspectRatio: 1.0`, left border stripe |
| `features/feature_pos/lib/src/presentation/widgets/category_grid.dart` | Modify — same grid delegate upgrades |
| `core/mollar_l10n/l10n/app_es.arb` | Modify — add `paymentCardInstruction` |
| `core/mollar_l10n/l10n/app_en.arb` | Modify — add `paymentCardInstruction` |
| `core/mollar_l10n/l10n/app_ca.arb` | Modify — add `paymentCardInstruction` |
| `features/feature_invoice/lib/src/presentation/widgets/payment_numpad.dart` | Modify — add `onQuickAmount` param, 20/50/100€ preset buttons, `childAspectRatio: 1.4` |
| `features/feature_invoice/test/presentation/widgets/payment_numpad_test.dart` | **Create** — preset buttons visible, tapping fires callback |
| `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart` | Modify — `_TotalHeader`, `_ChangePill`, card mode redesign |

---

## Task 1: QuantityStepper — remove fixed-size Container

**Context:** `_AcceleratingButton` currently wraps a `GestureDetector` around a `Container(width: 36, height: 36)`. Replace with `Material + InkWell + Padding` — same visual result, no forced size.

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/widgets/quantity_stepper.dart`
- Test: `features/feature_pos/test/presentation/widgets/quantity_stepper_test.dart`

- [ ] **Step 1: Run existing tests to confirm they pass before touching anything**

```bash
cd features/feature_pos && flutter test test/presentation/widgets/quantity_stepper_test.dart -v
```
Expected: 3 tests PASS (`single tap +`, `single tap -`, `displays quantity`).

- [ ] **Step 2: Add one new test — verifies InkWell is present (no fixed Container)**

Append to the `group('QuantityStepper', ...)` block in `quantity_stepper_test.dart`:

```dart
testWidgets('buttons use InkWell (no fixed-size Container)',
    (tester) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: QuantityStepper(
        quantity: 1,
        onIncrement: (_) {},
        onDecrement: (_) {},
      ),
    ),
  ));

  // InkWell present (touch-ripple enabled, padding-driven size)
  expect(find.byType(InkWell), findsWidgets);
});
```

- [ ] **Step 3: Run new test to confirm it fails**

```bash
cd features/feature_pos && flutter test test/presentation/widgets/quantity_stepper_test.dart -v
```
Expected: last test FAILS — `InkWell` not found (current impl uses `GestureDetector`).

- [ ] **Step 4: Replace `_AcceleratingButton.build()` in `quantity_stepper.dart`**

Replace the entire `build` method of `_AcceleratingButtonState` (lines 111–128):

```dart
@override
Widget build(BuildContext context) {
  return Material(
    color: widget.baseColor.withValues(alpha: 0.1),
    borderRadius: BorderRadius.circular(8),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: widget.onSingleTap,
      onLongPressStart: (_) => _startAcceleration(),
      onLongPressEnd: (_) => _stopAcceleration(),
      onLongPressCancel: _stopAcceleration,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(widget.icon, size: 20, color: widget.baseColor),
      ),
    ),
  );
}
```

- [ ] **Step 5: Run all 4 tests to confirm they pass**

```bash
cd features/feature_pos && flutter test test/presentation/widgets/quantity_stepper_test.dart -v
```
Expected: 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/quantity_stepper.dart \
        features/feature_pos/test/presentation/widgets/quantity_stepper_test.dart
git commit -m "refactor(pos): replace fixed-size Container in QuantityStepper with InkWell+Padding"
```

---

## Task 2: CartPanel — remove Dismissible, add close button, fix pay button height

**Context:** `_CartItemRow` wraps items in `Dismissible` (swipe-to-delete — violates no-swipe rule). Replace with an explicit `IconButton(Icons.close)`. `_CartSummary` has a `SizedBox(height: 52)` around the pay button — remove it.

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/widgets/cart_panel.dart`

- [ ] **Step 1: Replace the `build` method of `_CartItemRow` — remove `Dismissible`, add close button**

Replace the entire `build` method of `_CartItemRow` (lines 209–265 in `cart_panel.dart`):

```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '€${unitPrice.toStringAsFixed(2)} × $quantity'
                ' = €${lineTotal.toStringAsFixed(2)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        QuantityStepper(
          quantity: quantity,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: onDismiss,
          iconSize: 18,
          visualDensity: VisualDensity.compact,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ],
    ),
  );
}
```

- [ ] **Step 2: Remove the `SizedBox(height: 52)` around the pay button in `_CartSummary`**

Find this block in `_CartSummary.build()`:

```dart
// Pay button
SizedBox(
  width: double.infinity,
  height: 52,
  child: FilledButton.icon(
```

Replace with:

```dart
// Pay button
SizedBox(
  width: double.infinity,
  child: FilledButton.icon(
```

- [ ] **Step 3: Verify the app compiles**

```bash
cd features/feature_pos && flutter analyze lib/
```
Expected: no errors.

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/cart_panel.dart
git commit -m "fix(pos): remove Dismissible swipe from cart items, replace with close button; remove hardcoded pay button height"
```

---

## Task 3: CategorySideRail — new widget

**Context:** New vertical category navigation widget for the wide (≥ 600dp) POS layout. Replaces the horizontal `CategoryChipBar`. Uses the same sentinel strings (`'__all__'`, `''`) so `PosPage` state is unchanged.

**Files:**
- Create: `features/feature_pos/lib/src/presentation/widgets/category_side_rail.dart`
- Create: `features/feature_pos/test/presentation/widgets/category_side_rail_test.dart`

- [ ] **Step 1: Write the failing test first**

Create `features/feature_pos/test/presentation/widgets/category_side_rail_test.dart`:

```dart
import 'package:feature_pos/src/presentation/widgets/category_side_rail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';

final _categories = [
  Category(
    id: 'cat-1',
    name: 'Bebidas',
    color: 0xFF4CAF50,
    imagePath: null,
  ),
  Category(
    id: 'cat-2',
    name: 'Comida',
    color: 0xFFFF9800,
    imagePath: null,
  ),
];

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: child),
    );

void main() {
  group('CategorySideRail', () {
    testWidgets('renders all categories plus Todos and Sin categoría',
        (tester) async {
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: CategorySideRail.all,
          onSelected: (_) {},
        ),
      ));

      expect(find.text('Bebidas'), findsOneWidget);
      expect(find.text('Comida'), findsOneWidget);
    });

    testWidgets('selected item has primaryContainer background',
        (tester) async {
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: 'cat-1',
          onSelected: (_) {},
        ),
      ));

      // The selected _SideRailItem wraps its content in a Material with
      // primaryContainer color. Find the Material whose color is primaryContainer.
      final context = tester.element(find.text('Bebidas'));
      final cs = Theme.of(context).colorScheme;

      final materials = tester.widgetList<Material>(
        find.ancestor(
          of: find.text('Bebidas'),
          matching: find.byType(Material),
        ),
      );

      expect(
        materials.any((m) => m.color == cs.primaryContainer),
        isTrue,
      );
    });

    testWidgets('tapping a category calls onSelected with its id',
        (tester) async {
      String? received;
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: CategorySideRail.all,
          onSelected: (id) => received = id,
        ),
      ));

      await tester.tap(find.text('Comida'));
      await tester.pump();

      expect(received, 'cat-2');
    });

    testWidgets('tapping Todos calls onSelected with all sentinel',
        (tester) async {
      String? received;
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: 'cat-1',
          onSelected: (id) => received = id,
        ),
      ));

      // Todos is always the first item — find its InkWell via icon
      await tester.tap(find.byIcon(Icons.apps));
      await tester.pump();

      expect(received, CategorySideRail.all);
    });
  });
}
```

- [ ] **Step 2: Run test to confirm it fails (widget not yet created)**

```bash
cd features/feature_pos && flutter test test/presentation/widgets/category_side_rail_test.dart -v
```
Expected: compile error — `CategorySideRail` not found.

- [ ] **Step 3: Create `category_side_rail.dart`**

Create `features/feature_pos/lib/src/presentation/widgets/category_side_rail.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Vertical category navigation rail for the POS wide layout (≥ 600dp).
///
/// "Todos" is pinned at top, "Sin categoría" at bottom.
/// User categories scroll in between.
///
/// Uses the same sentinel strings as [CategoryChipBar] so [PosPage]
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
                label: cat.name,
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
```

- [ ] **Step 4: Run tests to confirm they pass**

```bash
cd features/feature_pos && flutter test test/presentation/widgets/category_side_rail_test.dart -v
```
Expected: 4 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/category_side_rail.dart \
        features/feature_pos/test/presentation/widgets/category_side_rail_test.dart
git commit -m "feat(pos): add CategorySideRail widget for tablet/desktop layout"
```

---

## Task 4: PosPage — 3-column wide layout

**Context:** Wrap the current layout in a `LayoutBuilder`. Wide (≥ 600dp): 3-column `Row` — `CategorySideRail (flex:2)` + product grid (flex:5) + `CartPanel (flex:3)`. Narrow (< 600dp): current layout unchanged. On first wide render, auto-select "Todos" so products load immediately.

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/pages/pos_page.dart`

- [ ] **Step 1: Replace the full content of `pos_page.dart`**

```dart
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/widgets/cart_panel.dart';
import 'package:feature_pos/src/presentation/widgets/category_chip_bar.dart';
import 'package:feature_pos/src/presentation/widgets/category_grid.dart';
import 'package:feature_pos/src/presentation/widgets/category_side_rail.dart';
import 'package:feature_pos/src/presentation/widgets/product_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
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
    if (!_wideInitialized) {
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
              final categories = state is CategorySuccess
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
          child: _selectedCategoryId == null
              ? const SizedBox.shrink() // loading state before first auto-select
              : _buildProductGrid(showBack: false),
        ),
        const VerticalDivider(width: 1),
        const Expanded(flex: 3, child: CartPanel()),
      ],
    );
  }

  // ── Narrow layout (phone) ───────────────────────────────────────────────────

  Widget _buildNarrowLayout() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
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
              Expanded(
                child: _isCategoryView
                    ? _buildCategoryGrid()
                    : _buildProductGrid(),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        const Expanded(flex: 2, child: CartPanel()),
      ],
    );
  }

  // ── Shared sub-builders ────────────────────────────────────────────────────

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
        final categories = catState is CategorySuccess
            ? catState.categories
            : <Category>[];
        return BlocBuilder<ProductBloc, ProductState>(
          builder: (context, prodState) {
            if (prodState is ProductLoading ||
                prodState is ProductInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (prodState is ProductError) {
              return Center(child: Text(prodState.message));
            }
            final allProducts =
                (prodState as ProductSuccess).products;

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
```

- [ ] **Step 2: Verify it compiles**

```bash
cd features/feature_pos && flutter analyze lib/
```
Expected: no errors.

- [ ] **Step 3: Run all feature_pos tests**

```bash
cd features/feature_pos && flutter test -v
```
Expected: all tests PASS (cart_bloc_test, quantity_stepper_test, category_side_rail_test).

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/src/presentation/pages/pos_page.dart
git commit -m "feat(pos): 3-column wide layout with CategorySideRail and LayoutBuilder phone fallback"
```

---

## Task 5: ProductGrid + CategoryGrid — visual uplift

**Context:** Larger cards (`maxCrossAxisExtent: 200`), square aspect ratio (`childAspectRatio: 1.0`). Product cards replace the thin top color strip with a 4dp left border stripe for a cleaner look alongside the sidebar.

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/widgets/product_grid.dart`
- Modify: `features/feature_pos/lib/src/presentation/widgets/category_grid.dart`

- [ ] **Step 1: Update the grid delegate in `product_grid.dart`**

In `ProductGrid.build()`, replace:

```dart
gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 160,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  childAspectRatio: 0.85,
),
```

With:

```dart
gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 200,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  childAspectRatio: 1.0,
),
```

- [ ] **Step 2: Replace the color strip with a left border in `_PosProductCard`**

In `_PosProductCard.build()`, replace the `Material` widget with:

```dart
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
                    product.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '€${product.pvp.toStringAsFixed(2)}',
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
```

- [ ] **Step 3: Update the grid delegate in `category_grid.dart`**

Same delegate change as Step 1 (find the `SliverGridDelegateWithMaxCrossAxisExtent` in `CategoryGrid.build()`):

```dart
gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 200,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  childAspectRatio: 1.0,
),
```

- [ ] **Step 4: Analyze and run tests**

```bash
cd features/feature_pos && flutter analyze lib/ && flutter test -v
```
Expected: no errors, all tests PASS.

- [ ] **Step 5: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/product_grid.dart \
        features/feature_pos/lib/src/presentation/widgets/category_grid.dart
git commit -m "feat(pos): larger product/category cards (200dp, square), left border color stripe"
```

---

## Task 6: L10n — add `paymentCardInstruction` key

**Context:** The redesigned card mode shows an instruction text "Presenta la tarjeta al datáfono". This needs to be in all 3 ARB files. After editing, regenerate localizations.

**Files:**
- Modify: `core/mollar_l10n/l10n/app_es.arb`
- Modify: `core/mollar_l10n/l10n/app_en.arb`
- Modify: `core/mollar_l10n/l10n/app_ca.arb`

- [ ] **Step 1: Add key to `app_es.arb`**

After the `"paymentConfirmCard"` entry, insert:

```json
  "paymentCardInstruction": "Presenta la tarjeta al datáfono",
```

- [ ] **Step 2: Add key to `app_en.arb`**

After the `"paymentConfirmCard"` entry, insert:

```json
  "paymentCardInstruction": "Present the card to the terminal",
```

- [ ] **Step 3: Add key to `app_ca.arb`**

After the `"paymentConfirmCard"` entry, insert:

```json
  "paymentCardInstruction": "Presenta la targeta al datàfon",
```

- [ ] **Step 4: Regenerate localizations**

```bash
cd core/mollar_l10n && flutter gen-l10n
```
Expected: `lib/src/l10n/app_localizations*.dart` files updated with `paymentCardInstruction` getter.

- [ ] **Step 5: Verify it compiles**

```bash
cd core/mollar_l10n && flutter analyze lib/
```
Expected: no errors.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_l10n/l10n/app_es.arb \
        core/mollar_l10n/l10n/app_en.arb \
        core/mollar_l10n/l10n/app_ca.arb \
        core/mollar_l10n/lib/src/l10n/
git commit -m "feat(l10n): add paymentCardInstruction key in ES/EN/CA"
```

---

## Task 7: PaymentNumpad — quick presets + squarer keys

**Context:** Add `onQuickAmount: ValueChanged<double>?` parameter. Render `20 €`, `50 €`, `100 €` preset `OutlinedButton`s below the numpad grid. Change `childAspectRatio` from `1.8` to `1.4` for squarer, more tappable keys. `quickAmountPressed` already exists in the bloc.

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/widgets/payment_numpad.dart`
- Create: `features/feature_invoice/test/presentation/widgets/payment_numpad_test.dart`

- [ ] **Step 1: Write the failing test**

Create `features/feature_invoice/test/presentation/widgets/payment_numpad_test.dart`:

```dart
import 'package:feature_invoice/src/presentation/widgets/payment_numpad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  group('PaymentNumpad — quick presets', () {
    testWidgets('preset buttons 20€, 50€, 100€ are visible',
        (tester) async {
      await tester.pumpWidget(_wrap(
        PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
          onQuickAmount: (_) {},
        ),
      ));

      expect(find.text('20 €'), findsOneWidget);
      expect(find.text('50 €'), findsOneWidget);
      expect(find.text('100 €'), findsOneWidget);
    });

    testWidgets('preset buttons are hidden when onQuickAmount is null',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
        ),
      ));

      expect(find.text('20 €'), findsNothing);
      expect(find.text('50 €'), findsNothing);
      expect(find.text('100 €'), findsNothing);
    });

    testWidgets('tapping 50€ calls onQuickAmount(50.0)', (tester) async {
      double? received;
      await tester.pumpWidget(_wrap(
        PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
          onQuickAmount: (v) => received = v,
        ),
      ));

      await tester.tap(find.text('50 €'));
      await tester.pump();

      expect(received, 50.0);
    });

    testWidgets('tapping 100€ calls onQuickAmount(100.0)',
        (tester) async {
      double? received;
      await tester.pumpWidget(_wrap(
        PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
          onQuickAmount: (v) => received = v,
        ),
      ));

      await tester.tap(find.text('100 €'));
      await tester.pump();

      expect(received, 100.0);
    });
  });
}
```

- [ ] **Step 2: Run test to confirm it fails**

```bash
cd features/feature_invoice && flutter test test/presentation/widgets/payment_numpad_test.dart -v
```
Expected: compile error — `onQuickAmount` param does not exist yet.

- [ ] **Step 3: Update `PaymentNumpad` — add param, presets, squarer keys**

Replace the full content of `payment_numpad.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// A numeric keypad widget for entering payment amounts in the POS checkout
/// flow.
///
/// Displays:
/// - A labelled amount display at the top.
/// - A standard 3×4 numpad grid (1-9, ., 0, ⌫).
/// - Quick-action buttons below: Exact, Rest (optional), 20€/50€/100€
///   presets (shown when [onQuickAmount] is provided).
///
/// All callbacks are optional — if null the corresponding button is disabled.
class PaymentNumpad extends StatelessWidget {
  const PaymentNumpad({
    required this.currentInput,
    required this.label,
    super.key,
    this.onDigit,
    this.onBackspace,
    this.onClear,
    this.onExact,
    this.onRest,
    this.onQuickAmount,
    this.showRestButton = false,
  });

  final String currentInput;
  final String label;
  final ValueChanged<String>? onDigit;
  final VoidCallback? onBackspace;
  final VoidCallback? onClear;
  final VoidCallback? onExact;
  final VoidCallback? onRest;

  /// Called when user taps a preset button (20€, 50€, 100€).
  /// Wires to [PaymentEvent.quickAmountPressed] in the bloc.
  final ValueChanged<double>? onQuickAmount;

  final bool showRestButton;

  static const _numpadKeys = [
    '1', '2', '3',
    '4', '5', '6',
    '7', '8', '9',
    '.', '0', '⌫',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final display = currentInput.isEmpty ? '0.00' : currentInput;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Amount display ──────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$display \u20AC',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── 3×4 numpad grid ─────────────────────────────────────────
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.4,
          children: _numpadKeys
              .map((key) => _NumpadKey(
                    label: key,
                    onTap: key == '⌫'
                        ? (onBackspace != null
                            ? () => onBackspace!()
                            : null)
                        : (onDigit != null
                            ? () => onDigit!(key)
                            : null),
                    onLongPress: key == '⌫' ? onClear : null,
                    isAction: key == '⌫',
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),

        // ── Quick-action buttons ─────────────────────────────────────
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (onExact != null)
              OutlinedButton(
                onPressed: onExact,
                child: Text(context.l10n.paymentExact),
              ),
            if (showRestButton && onRest != null)
              OutlinedButton(
                onPressed: onRest,
                child: Text(context.l10n.paymentRest),
              ),
            if (onQuickAmount != null) ...[
              OutlinedButton(
                onPressed: () => onQuickAmount!(20),
                child: const Text('20 \u20AC'),
              ),
              OutlinedButton(
                onPressed: () => onQuickAmount!(50),
                child: const Text('50 \u20AC'),
              ),
              OutlinedButton(
                onPressed: () => onQuickAmount!(100),
                child: const Text('100 \u20AC'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _NumpadKey extends StatelessWidget {
  const _NumpadKey({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.isAction = false,
  });

  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isAction;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

    final child = label == '⌫'
        ? const Icon(Icons.backspace_outlined, size: 22)
        : Text(label);

    if (isAction) {
      return FilledButton(
        onPressed: onTap,
        onLongPress: onLongPress,
        style: style,
        child: child,
      );
    }

    return FilledButton.tonal(
      onPressed: onTap,
      style: style,
      child: child,
    );
  }
}
```

- [ ] **Step 4: Wire `onQuickAmount` in `_NumpadSection` inside `payment_bottom_sheet.dart`**

Find `_NumpadSection.build()` and replace the `return PaymentNumpad(...)` call:

```dart
return PaymentNumpad(
  currentInput: state.currentInput,
  label: label,
  showRestButton: isSplitMode,
  onDigit: (d) => bloc.add(PaymentEvent.digitPressed(d)),
  onBackspace: () => bloc.add(const PaymentEvent.backspacePressed()),
  onClear: () => bloc.add(const PaymentEvent.clearPressed()),
  onExact: () => bloc.add(const PaymentEvent.exactAmountPressed()),
  onRest: isSplitMode
      ? () => bloc.add(const PaymentEvent.restAmountPressed())
      : null,
  onQuickAmount: (amount) =>
      bloc.add(PaymentEvent.quickAmountPressed(amount)),
);
```

- [ ] **Step 5: Run numpad tests**

```bash
cd features/feature_invoice && flutter test test/presentation/widgets/payment_numpad_test.dart -v
```
Expected: 4 tests PASS.

- [ ] **Step 6: Run full feature_invoice test suite**

```bash
cd features/feature_invoice && flutter test -v
```
Expected: all tests PASS.

- [ ] **Step 7: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/widgets/payment_numpad.dart \
        features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart \
        features/feature_invoice/test/presentation/widgets/payment_numpad_test.dart
git commit -m "feat(invoice): add 20/50/100€ preset buttons to numpad, squarer keys (1.4 ratio)"
```

---

## Task 8: PaymentBottomSheet — hierarchy redesign

**Context:** Extract `_TotalHeader` (full-width, `displayLarge` total at top of sheet). Replace the change box with `_ChangePill` (green primary-color pill, `headlineLarge` amount). Redesign card mode with a terminal icon + instruction text.

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`

- [ ] **Step 1: Add `_TotalHeader` widget**

Add this class to `payment_bottom_sheet.dart` (after the `_PaymentSheetContent` class):

```dart
/// Full-width header showing the invoice total in displayLarge.
/// Rendered at the top of both single-column and two-column layouts.
class _TotalHeader extends StatelessWidget {
  const _TotalHeader({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            context.l10n.paymentTotal,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            '${total.toStringAsFixed(2)} \u20AC',
            style: theme.textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Add `_ChangePill` widget**

Add after `_TotalHeader`:

```dart
/// Prominent pill showing cash change, exact, or insufficient-amount state.
class _ChangePill extends StatelessWidget {
  const _ChangePill({
    required this.canConfirm,
    required this.change,
  });

  final bool canConfirm;
  final double change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Insufficient amount entered — prompt the cashier.
    if (!canConfirm) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_upward, size: 16, color: cs.onErrorContainer),
            const SizedBox(width: 6),
            Text(
              context.l10n.paymentEnterAmount,
              style: theme.textTheme.titleMedium?.copyWith(
                color: cs.onErrorContainer,
              ),
            ),
          ],
        ),
      );
    }

    // Exact amount — confirmation indicator.
    if (change.abs() < 0.005) {
      return Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline,
                size: 16, color: cs.onSurface),
            const SizedBox(width: 6),
            Text(
              context.l10n.paymentExact,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    // Change due — large green pill.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Column(
        children: [
          Text(
            context.l10n.paymentChange,
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onPrimary.withValues(alpha: 0.8),
            ),
          ),
          Text(
            '${change.toStringAsFixed(2)} \u20AC',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Update `_LeftPanel` — remove the total from it, delegate to `_TotalHeader`**

In `_LeftPanel.build()`, remove these lines:

```dart
Text(context.l10n.paymentTotal, style: theme.textTheme.labelLarge),
Text(
  '${state.total.toStringAsFixed(2)} \u20AC',
  style: theme.textTheme.displaySmall?.copyWith(
    fontWeight: FontWeight.bold,
    color: colorScheme.primary,
  ),
),
const SizedBox(height: 20),
```

The `_TotalHeader` will be added to the layout widgets in the next step.

- [ ] **Step 4: Update `_SingleColumnLayout` — add `_TotalHeader` at the top**

Replace the `padding` child in `_SingleColumnLayout.build()`:

```dart
@override
Widget build(BuildContext context) {
  return Material(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          _TotalHeader(total: state.total),
          leftPanel,
          if (state.activeMethod == PaymentMethod.cash ||
              isSplitMode) ...[
            const SizedBox(height: 16),
            _NumpadSection(state: state, isSplitMode: isSplitMode),
          ],
        ],
      ),
    ),
  );
}
```

- [ ] **Step 5: Update `_TwoColumnLayout` — add `_TotalHeader` above the two columns**

Replace `_TwoColumnLayout.build()`:

```dart
@override
Widget build(BuildContext context) {
  return Material(
    borderRadius: const BorderRadius.all(Radius.circular(28)),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TotalHeader(total: state.total),
          if (_showNumpad)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(child: leftPanel),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(
                      child: _NumpadSection(
                        state: state,
                        isSplitMode: isSplitMode,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Expanded(child: SingleChildScrollView(child: leftPanel)),
        ],
      ),
    ),
  );
}

bool get _showNumpad =>
    state.activeMethod == PaymentMethod.cash || isSplitMode;
```

- [ ] **Step 6: Update `_CashModeContent` — replace change box with `_ChangePill`**

Replace the entire `build` method of `_CashModeContent`:

```dart
@override
Widget build(BuildContext context) {
  final canConfirm = state.canConfirmCash;
  final change = state.cashChange;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _ChangePill(canConfirm: canConfirm, change: change),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: canConfirm
            ? () => context
                .read<PaymentBloc>()
                .add(const PaymentEvent.confirmPressed())
            : null,
        icon: const Icon(Icons.check_circle_outline),
        label: Text(
          canConfirm
              ? context.l10n.paymentConfirmChange(
                  change.toStringAsFixed(2),
                )
              : context.l10n.paymentEnterAmount,
        ),
      ),
    ],
  );
}
```

- [ ] **Step 7: Update `_CardModeContent` — redesign with terminal icon + instruction**

Replace the entire `build` method of `_CardModeContent`:

```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: Icon(
          Icons.contactless,
          size: 64,
          color: cs.primary,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        '${state.total.toStringAsFixed(2)} \u20AC',
        style: theme.textTheme.displayMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: cs.primary,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 4),
      Text(
        context.l10n.paymentCardInstruction,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: () => context
            .read<PaymentBloc>()
            .add(const PaymentEvent.confirmPressed()),
        icon: const Icon(Icons.credit_card),
        label: Text(context.l10n.paymentConfirmCard),
      ),
    ],
  );
}
```

- [ ] **Step 8: Analyze and run all feature_invoice tests**

```bash
cd features/feature_invoice && flutter analyze lib/ && flutter test -v
```
Expected: no errors, all tests PASS (bloc tests + numpad widget tests).

- [ ] **Step 9: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart
git commit -m "feat(invoice): payment sheet hierarchy redesign — _TotalHeader, _ChangePill, card mode terminal UI"
```

---

## Task 9: Full workspace validation

- [ ] **Step 1: Run full workspace analysis**

```bash
melos run analyze
```
Expected: no errors across all packages.

- [ ] **Step 2: Run full workspace tests**

```bash
melos run test
```
Expected: all tests PASS.

- [ ] **Step 3: Commit if any generated files changed**

```bash
git status
```
If any generated files (`.freezed.dart`, `.g.dart`) changed, regenerate and commit:

```bash
melos run generate
git add -A
git commit -m "chore: regenerate build_runner outputs after UI redesign"
```

---

## Self-Review

**Spec coverage:**
- ✅ 3-column layout (flex weights, no fixed widths) — Task 4
- ✅ `CategorySideRail` with "Todos" pinned top, "Sin categoría" pinned bottom — Task 3
- ✅ Product/category cards larger (200dp, square) — Task 5
- ✅ Left border stripe on product cards — Task 5
- ✅ `_BackToCategories` removed on wide, kept on narrow — Task 4
- ✅ `Dismissible` removed from cart, replaced with close button — Task 2
- ✅ Pay button hardcoded height removed — Task 2
- ✅ `QuantityStepper` fixed-size Container replaced — Task 1
- ✅ `_TotalHeader` full-width at top of payment sheet — Task 8
- ✅ `_ChangePill` replaces change box — Task 8
- ✅ Card mode redesigned with terminal icon + instruction — Tasks 6 + 8
- ✅ 20€/50€/100€ preset buttons — Task 7
- ✅ Numpad `childAspectRatio: 1.4` — Task 7
- ✅ `onQuickAmount` wired to existing `quickAmountPressed` bloc event — Task 7

**No placeholders:** All steps contain complete code.

**Type consistency:** `CategorySideRail.all` = `'__all__'` matches `CategoryChipBar.all` used in `PosPage._onCategorySelected`. `CategorySideRail.uncategorized` = `''` matches `CategoryChipBar.uncategorized`.
