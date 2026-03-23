# POS Main Screen Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the current IssueInvoicePage with a tablet-first POS main screen where staff tap products from a category grid to build a live cart, then pay.

**Architecture:** New `feature_pos` feature with a `CartBloc` managing in-memory cart state (list of `CartItem`). The POS screen is a two-panel layout: left panel shows category chips + product grid, right panel shows the live cart + summary + pay button. Tapping a product adds it to the cart (or increments quantity). Quantity controls support press-and-hold acceleration. "Pay" converts the cart into an `Invoice` via the existing `IssueInvoiceUseCase`.

**Cross-feature import note:** The POS route file provides `CategoryBloc` and `ProductBloc` (from `feature_catalog`) at the route level, same pattern as `catalog_routes.dart`. The POS page itself uses `BlocBuilder` on these. This is a pragmatic tradeoff: creating duplicate BLoCs/use-cases for loading products would be pure over-engineering since the data is identical. The coupling is limited to read-only consumption of catalog state.

**Tech Stack:** Flutter, flutter_bloc (CartBloc), freezed (events/states/entity), go_router, get_it, fpdart, existing design system molecules.

---

## File Structure

### New files (feature_pos)

| File | Responsibility |
|------|----------------|
| `lib/features/feature_pos/domain/entities/cart_item.dart` | `CartItem` freezed entity (product, quantity) |
| `lib/features/feature_pos/presentation/bloc/cart_bloc.dart` | Cart state management |
| `lib/features/feature_pos/presentation/bloc/cart_event.dart` | Cart events (add, remove, update qty, clear) |
| `lib/features/feature_pos/presentation/bloc/cart_state.dart` | Cart state (items list, computed totals) |
| `lib/features/feature_pos/presentation/pages/pos_page.dart` | Main POS page (two-panel layout) |
| `lib/features/feature_pos/presentation/widgets/category_chip_bar.dart` | Horizontal scrollable category chips |
| `lib/features/feature_pos/presentation/widgets/product_grid.dart` | Grid of tappable product cards |
| `lib/features/feature_pos/presentation/widgets/cart_panel.dart` | Right-side cart list + summary + pay |
| `lib/features/feature_pos/presentation/widgets/quantity_stepper.dart` | +/- buttons with long-press acceleration |
| `lib/features/feature_pos/di/pos_injection.dart` | DI registration for feature_pos |
| `lib/features/feature_pos/routes/pos_routes.dart` | Route definition for `/` |
| `test/features/feature_pos/presentation/bloc/cart_bloc_test.dart` | CartBloc unit tests |
| `test/features/feature_pos/presentation/widgets/quantity_stepper_test.dart` | QuantityStepper widget tests |

### Modified files

| File | Change |
|------|--------|
| `lib/app/di/injection.dart` | Add `registerPosFeature(sl)` call |
| `lib/app/router/app_router.dart` | Add POS routes, change `initialLocation` to `/` |
| `lib/app/scaffold/navigation_config.dart` | Replace Invoice item with POS item, update routes |
| `lib/features/feature_invoice/routes/invoice_routes.dart` | Remove `/invoice` parent route; keep history as top-level `/history` |

### Removed files

| File | Reason |
|------|--------|
| `lib/features/feature_invoice/presentation/pages/issue_invoice_page.dart` | Replaced by POS screen |
| `lib/features/feature_invoice/presentation/bloc/invoice_bloc.dart` | Replaced by CartBloc → IssueInvoiceUseCase |
| `lib/features/feature_invoice/presentation/bloc/invoice_event.dart` | No longer needed |
| `lib/features/feature_invoice/presentation/bloc/invoice_state.dart` | No longer needed |
| `lib/features/feature_invoice/presentation/bloc/invoice_event.freezed.dart` | Generated file |
| `lib/features/feature_invoice/presentation/bloc/invoice_state.freezed.dart` | Generated file |
| `lib/features/feature_invoice/presentation/pages/issue_invoice_page_preview.dart` | Preview of removed page |

### Additionally modified files

| File | Change |
|------|--------|
| `lib/features/feature_invoice/presentation/pages/invoice_list_page.dart` | Change `goNamed('issue_invoice')` → `goNamed('pos')` |
| `lib/core/design_system/organisms/mollar_side_rail.dart` | Fix `_isActive` for root `/` route |

---

## Task 1: CartItem domain entity

**Files:**
- Create: `lib/features/feature_pos/domain/entities/cart_item.dart`

- [ ] **Step 1: Create CartItem entity**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

part 'cart_item.freezed.dart';

@freezed
abstract class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required Product product,
    required int quantity,
  }) = _CartItem;

  /// Line total (tax-inclusive).
  double get lineTotal => product.pvp * quantity;

  /// Tax amount for this line.
  double get taxAmount =>
      lineTotal - (lineTotal / (1 + product.ivaType.rate / 100));
}
```

- [ ] **Step 2: Run build_runner to generate freezed code**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: generates `cart_item.freezed.dart`

- [ ] **Step 3: Verify no analysis errors**

Run: `dart analyze lib/features/feature_pos/domain/entities/`
Expected: No issues found

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_pos/domain/
git commit -m "feat(pos): add CartItem domain entity"
```

---

## Task 2: Cart BLoC (events, state, bloc)

**Files:**
- Create: `lib/features/feature_pos/presentation/bloc/cart_event.dart`
- Create: `lib/features/feature_pos/presentation/bloc/cart_state.dart`
- Create: `lib/features/feature_pos/presentation/bloc/cart_bloc.dart`
- Test: `test/features/feature_pos/presentation/bloc/cart_bloc_test.dart`

- [ ] **Step 1: Create cart events**

```dart
// cart_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';

part 'cart_event.freezed.dart';

@freezed
sealed class CartEvent with _$CartEvent {
  /// Add one unit of a product (or increment if already in cart).
  const factory CartEvent.addProduct({
    required Product product,
  }) = CartProductAdded;

  /// Remove one unit. If quantity reaches 0, remove the line entirely.
  const factory CartEvent.decrementProduct({
    required String productId,
  }) = CartProductDecremented;

  /// Set an exact quantity for a product. If 0, removes the line.
  const factory CartEvent.setQuantity({
    required String productId,
    required int quantity,
  }) = CartQuantitySet;

  /// Remove a product line entirely regardless of quantity.
  const factory CartEvent.removeProduct({
    required String productId,
  }) = CartProductRemoved;

  /// Clear the entire cart (after payment or cancel).
  const factory CartEvent.cleared() = CartCleared;

  /// Submit the cart as an invoice.
  const factory CartEvent.checkoutPressed() = CartCheckoutPressed;
}
```

- [ ] **Step 2: Create cart state**

```dart
// cart_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/features/feature_pos/domain/entities/cart_item.dart';

part 'cart_state.freezed.dart';

@freezed
abstract class CartState with _$CartState {
  const CartState._();

  const factory CartState({
    @Default([]) List<CartItem> items,
    @Default(false) bool isProcessing,
    String? checkoutError,
    String? checkoutInvoiceId,
  }) = _CartState;

  int get totalItems => items.fold<int>(0, (sum, i) => sum + i.quantity);

  double get subtotal {
    // Sum of base prices (before tax) for all items.
    return items.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal - item.taxAmount,
    );
  }

  double get totalTax => items.fold<double>(0, (sum, i) => sum + i.taxAmount);

  double get total => items.fold<double>(0, (sum, i) => sum + i.lineTotal);

  /// Group tax amounts by IVA type for the summary card.
  Map<IvaType, double> get taxBreakdown {
    final map = <IvaType, double>{};
    for (final item in items) {
      map.update(
        item.product.ivaType,
        (existing) => existing + item.taxAmount,
        ifAbsent: () => item.taxAmount,
      );
    }
    return map;
  }

  bool get isEmpty => items.isEmpty;
}
```

- [ ] **Step 3: Create cart bloc**

```dart
// cart_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_pos/domain/entities/cart_item.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_event.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({required IssueInvoiceUseCase issueInvoiceUseCase})
      : _issueInvoice = issueInvoiceUseCase,
        super(const CartState()) {
    on<CartProductAdded>(_onProductAdded);
    on<CartProductDecremented>(_onProductDecremented);
    on<CartQuantitySet>(_onQuantitySet);
    on<CartProductRemoved>(_onProductRemoved);
    on<CartCleared>(_onCleared);
    on<CartCheckoutPressed>(_onCheckout);
  }

  final IssueInvoiceUseCase _issueInvoice;

  void _onProductAdded(CartProductAdded event, Emitter<CartState> emit) {
    final items = List.of(state.items);
    final index = items.indexWhere((i) => i.product.id == event.product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    } else {
      items.add(CartItem(product: event.product, quantity: 1));
    }
    emit(state.copyWith(items: items, checkoutError: null, checkoutInvoiceId: null));
  }

  void _onProductDecremented(CartProductDecremented event, Emitter<CartState> emit) {
    final items = List.of(state.items);
    final index = items.indexWhere((i) => i.product.id == event.productId);
    if (index < 0) return;
    final current = items[index];
    if (current.quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index] = current.copyWith(quantity: current.quantity - 1);
    }
    emit(state.copyWith(items: items));
  }

  void _onQuantitySet(CartQuantitySet event, Emitter<CartState> emit) {
    final items = List.of(state.items);
    final index = items.indexWhere((i) => i.product.id == event.productId);
    if (index < 0) return;
    if (event.quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: event.quantity);
    }
    emit(state.copyWith(items: items));
  }

  void _onProductRemoved(CartProductRemoved event, Emitter<CartState> emit) {
    final items = state.items.where((i) => i.product.id != event.productId).toList();
    emit(state.copyWith(items: items));
  }

  void _onCleared(CartCleared event, Emitter<CartState> emit) {
    emit(const CartState());
  }

  Future<void> _onCheckout(CartCheckoutPressed event, Emitter<CartState> emit) async {
    if (state.isEmpty) return;
    emit(state.copyWith(isProcessing: true, checkoutError: null));

    final lineItems = state.items
        .map((item) => InvoiceLineItem(
              description: item.product.name,
              quantity: item.quantity,
              unitPrice: item.product.pvp,
              ivaType: item.product.ivaType,
              productId: item.product.id,
            ))
        .toList();

    final result = await _issueInvoice(IssueInvoiceParams(lineItems: lineItems));

    result.fold(
      (failure) => emit(state.copyWith(
        isProcessing: false,
        checkoutError: failure.message,
      )),
      (invoice) => emit(const CartState().copyWith(
        checkoutInvoiceId: invoice.id,
      )),
    );
  }
}
```

- [ ] **Step 4: Run build_runner**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Write CartBloc unit tests**

```dart
// test/features/feature_pos/presentation/bloc/cart_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_pos/domain/entities/cart_item.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_event.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_state.dart';

class MockIssueInvoiceUseCase extends Mock implements IssueInvoiceUseCase {}

void main() {
  late MockIssueInvoiceUseCase mockIssueInvoice;
  late CartBloc bloc;

  final testProduct = Product(
    id: 'p1',
    name: 'Coffee',
    ticketName: 'Coffee',
    pvp: 2.50,
    ivaType: IvaType.reducido,
  );

  final testProduct2 = Product(
    id: 'p2',
    name: 'Cake',
    ticketName: 'Cake',
    pvp: 4.00,
    ivaType: IvaType.general,
  );

  setUp(() {
    mockIssueInvoice = MockIssueInvoiceUseCase();
    bloc = CartBloc(issueInvoiceUseCase: mockIssueInvoice);
  });

  tearDown(() => bloc.close());

  group('CartBloc', () {
    test('initial state is empty cart', () {
      expect(bloc.state, const CartState());
      expect(bloc.state.isEmpty, isTrue);
    });

    blocTest<CartBloc, CartState>(
      'addProduct adds a new item with qty 1',
      build: () => bloc,
      act: (b) => b.add(CartProductAdded(product: testProduct)),
      expect: () => [
        CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'addProduct increments qty when product already in cart',
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 2)]),
      act: (b) => b.add(CartProductAdded(product: testProduct)),
      expect: () => [
        CartState(items: [CartItem(product: testProduct, quantity: 3)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'decrementProduct reduces qty by 1',
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 3)]),
      act: (b) => b.add(const CartProductDecremented(productId: 'p1')),
      expect: () => [
        CartState(items: [CartItem(product: testProduct, quantity: 2)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'decrementProduct removes item when qty reaches 0',
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      act: (b) => b.add(const CartProductDecremented(productId: 'p1')),
      expect: () => [
        const CartState(),
      ],
    );

    blocTest<CartBloc, CartState>(
      'removeProduct removes the line entirely',
      build: () => bloc,
      seed: () => CartState(items: [
        CartItem(product: testProduct, quantity: 5),
        CartItem(product: testProduct2, quantity: 2),
      ]),
      act: (b) => b.add(const CartProductRemoved(productId: 'p1')),
      expect: () => [
        CartState(items: [CartItem(product: testProduct2, quantity: 2)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'cleared resets cart to empty',
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 3)]),
      act: (b) => b.add(const CartCleared()),
      expect: () => [const CartState()],
    );

    blocTest<CartBloc, CartState>(
      'setQuantity updates to exact value',
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      act: (b) => b.add(const CartQuantitySet(productId: 'p1', quantity: 10)),
      expect: () => [
        CartState(items: [CartItem(product: testProduct, quantity: 10)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'setQuantity to 0 removes the line',
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 5)]),
      act: (b) => b.add(const CartQuantitySet(productId: 'p1', quantity: 0)),
      expect: () => [const CartState()],
    );
  });

  group('checkout', () {
    final invoiceResult = Invoice(
      id: 'inv-1',
      lineItems: const [],
      issuedAt: DateTime(2026, 3, 23),
      status: InvoiceStatus.issued,
    );

    blocTest<CartBloc, CartState>(
      'checkoutPressed issues invoice and clears cart on success',
      setUp: () {
        registerFallbackValue(IssueInvoiceParams(lineItems: []));
        when(() => mockIssueInvoice(any()))
            .thenAnswer((_) async => Right(invoiceResult));
      },
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 2)]),
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => [
        // isProcessing = true
        isA<CartState>().having((s) => s.isProcessing, 'isProcessing', true),
        // cart cleared + invoiceId set
        isA<CartState>()
            .having((s) => s.items, 'items', isEmpty)
            .having((s) => s.checkoutInvoiceId, 'invoiceId', 'inv-1')
            .having((s) => s.isProcessing, 'isProcessing', false),
      ],
    );

    blocTest<CartBloc, CartState>(
      'checkoutPressed emits error on failure',
      setUp: () {
        registerFallbackValue(IssueInvoiceParams(lineItems: []));
        when(() => mockIssueInvoice(any()))
            .thenAnswer((_) async => const Left(CacheFailure('DB error')));
      },
      build: () => bloc,
      seed: () => CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => [
        isA<CartState>().having((s) => s.isProcessing, 'isProcessing', true),
        isA<CartState>()
            .having((s) => s.checkoutError, 'error', 'DB error')
            .having((s) => s.isProcessing, 'isProcessing', false)
            .having((s) => s.items, 'items', isNotEmpty),
      ],
    );

    blocTest<CartBloc, CartState>(
      'checkoutPressed does nothing when cart is empty',
      build: () => bloc,
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => [],
    );
  });

  group('CartState computed properties', () {
    test('total, subtotal, taxBreakdown are correct', () {
      // Coffee: 2.50 PVP, 10% IVA → base = 2.50/1.10 ≈ 2.2727, tax ≈ 0.2273
      // Cake:   4.00 PVP, 21% IVA → base = 4.00/1.21 ≈ 3.3058, tax ≈ 0.6942
      final state = CartState(items: [
        CartItem(product: testProduct, quantity: 2),  // 5.00 total
        CartItem(product: testProduct2, quantity: 1), // 4.00 total
      ]);

      expect(state.total, closeTo(9.00, 0.01));
      expect(state.totalItems, 3);
      expect(state.taxBreakdown.containsKey(IvaType.reducido), isTrue);
      expect(state.taxBreakdown.containsKey(IvaType.general), isTrue);
    });
  });
}
```

- [ ] **Step 6: Run tests**

Run: `flutter test test/features/feature_pos/presentation/bloc/cart_bloc_test.dart`
Expected: All tests pass

- [ ] **Step 7: Commit**

```bash
git add lib/features/feature_pos/presentation/bloc/ test/features/feature_pos/
git commit -m "feat(pos): add CartBloc with events, state, and unit tests"
```

---

## Task 3: QuantityStepper widget (long-press acceleration)

**Files:**
- Create: `lib/features/feature_pos/presentation/widgets/quantity_stepper.dart`
- Test: `test/features/feature_pos/presentation/widgets/quantity_stepper_test.dart`

- [ ] **Step 1: Create QuantityStepper widget**

Acceleration curve: starts at +1 per 400ms, after 1s speeds to +5 per 300ms, after 3s speeds to +10 per 200ms.

```dart
// quantity_stepper.dart
import 'dart:async';

import 'package:flutter/material.dart';

/// A +/- stepper with long-press acceleration for POS quantity editing.
///
/// Single tap: ±1.
/// Long press: starts at +1 every 400ms, accelerates to +5 at 1s, +10 at 3s.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    super.key,
  });

  final int quantity;
  final ValueChanged<int> onIncrement;
  final ValueChanged<int> onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AcceleratingButton(
          icon: Icons.remove,
          baseColor: theme.colorScheme.error,
          onSingleTap: () => onDecrement(1),
          onAcceleratedTick: onDecrement,
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _AcceleratingButton(
          icon: Icons.add,
          baseColor: theme.colorScheme.primary,
          onSingleTap: () => onIncrement(1),
          onAcceleratedTick: onIncrement,
        ),
      ],
    );
  }
}

/// A single button that fires accelerating ticks on long press.
class _AcceleratingButton extends StatefulWidget {
  const _AcceleratingButton({
    required this.icon,
    required this.baseColor,
    required this.onSingleTap,
    required this.onAcceleratedTick,
  });

  final IconData icon;
  final Color baseColor;
  final VoidCallback onSingleTap;
  final ValueChanged<int> onAcceleratedTick;

  @override
  State<_AcceleratingButton> createState() => _AcceleratingButtonState();
}

class _AcceleratingButtonState extends State<_AcceleratingButton> {
  Timer? _timer;
  int _elapsed = 0; // milliseconds held

  // Acceleration tiers: (thresholdMs, stepSize, intervalMs)
  static const _tiers = [
    (threshold: 3000, step: 10, interval: 200),
    (threshold: 1000, step: 5, interval: 300),
    (threshold: 0, step: 1, interval: 400),
  ];

  void _startAcceleration() {
    _elapsed = 0;
    _scheduleNext();
  }

  void _scheduleNext() {
    final tier = _tiers.firstWhere((t) => _elapsed >= t.threshold);
    _timer = Timer(Duration(milliseconds: tier.interval), () {
      _elapsed += tier.interval;
      widget.onAcceleratedTick(tier.step);
      _scheduleNext();
    });
  }

  void _stopAcceleration() {
    _timer?.cancel();
    _timer = null;
    _elapsed = 0;
  }

  @override
  void dispose() {
    _stopAcceleration();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onSingleTap,
      onLongPressStart: (_) => _startAcceleration(),
      onLongPressEnd: (_) => _stopAcceleration(),
      onLongPressCancel: _stopAcceleration,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: widget.baseColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(widget.icon, size: 20, color: widget.baseColor),
      ),
    );
  }
}
```

- [ ] **Step 2: Write widget test**

```dart
// test/features/feature_pos/presentation/widgets/quantity_stepper_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/quantity_stepper.dart';

void main() {
  group('QuantityStepper', () {
    testWidgets('single tap on + calls onIncrement with 1', (tester) async {
      int? received;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 3,
            onIncrement: (v) => received = v,
            onDecrement: (_) {},
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.add));
      expect(received, 1);
    });

    testWidgets('single tap on - calls onDecrement with 1', (tester) async {
      int? received;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 3,
            onIncrement: (_) {},
            onDecrement: (v) => received = v,
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.remove));
      expect(received, 1);
    });

    testWidgets('displays the current quantity', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 7,
            onIncrement: (_) {},
            onDecrement: (_) {},
          ),
        ),
      ));

      expect(find.text('7'), findsOneWidget);
    });
  });
}
```

- [ ] **Step 3: Run tests**

Run: `flutter test test/features/feature_pos/presentation/widgets/quantity_stepper_test.dart`
Expected: All pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_pos/presentation/widgets/quantity_stepper.dart test/features/feature_pos/presentation/widgets/
git commit -m "feat(pos): add QuantityStepper with long-press acceleration"
```

---

## Task 4: CategoryChipBar and ProductGrid widgets

**Files:**
- Create: `lib/features/feature_pos/presentation/widgets/category_chip_bar.dart`
- Create: `lib/features/feature_pos/presentation/widgets/product_grid.dart`

- [ ] **Step 1: Create CategoryChipBar**

```dart
// category_chip_bar.dart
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
```

- [ ] **Step 2: Create ProductGrid**

```dart
// product_grid.dart
import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';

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
          'No products in this category.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.85,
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

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            // Color strip at top
            Container(height: 6, color: categoryColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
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
    );
  }
}
```

- [ ] **Step 3: Verify no analysis errors**

Run: `dart analyze lib/features/feature_pos/presentation/widgets/`
Expected: No issues found

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_pos/presentation/widgets/category_chip_bar.dart lib/features/feature_pos/presentation/widgets/product_grid.dart
git commit -m "feat(pos): add CategoryChipBar and ProductGrid widgets"
```

---

## Task 5: CartPanel widget

**Files:**
- Create: `lib/features/feature_pos/presentation/widgets/cart_panel.dart`

- [ ] **Step 1: Create CartPanel**

This widget shows the cart item list, quantity steppers, summary, and pay button. It reads from `CartBloc` via `BlocBuilder`.

```dart
// cart_panel.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_event.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_state.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/widgets/quantity_stepper.dart';

/// Right-side panel displaying the current cart, totals, and pay button.
class CartPanel extends StatelessWidget {
  const CartPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<CartBloc, CartState>(
      listenWhen: (prev, curr) => curr.checkoutInvoiceId != null && prev.checkoutInvoiceId == null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice issued successfully!')),
        );
      },
      builder: (context, state) {
        return Container(
          color: theme.colorScheme.surfaceContainerLow,
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Current Order',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (!state.isEmpty)
                      TextButton.icon(
                        onPressed: () => context.read<CartBloc>().add(const CartCleared()),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Clear'),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Cart items list
              Expanded(
                child: state.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_shopping_cart,
                              size: 48,
                              color: theme.colorScheme.outlineVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap a product to start',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: state.items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          return _CartItemRow(
                            productId: item.product.id,
                            name: item.product.name,
                            unitPrice: item.product.pvp,
                            quantity: item.quantity,
                            lineTotal: item.lineTotal,
                            onIncrement: (step) => context.read<CartBloc>().add(
                                  CartQuantitySet(
                                    productId: item.product.id,
                                    quantity: item.quantity + step,
                                  ),
                                ),
                            onDecrement: (step) => context.read<CartBloc>().add(
                                  CartQuantitySet(
                                    productId: item.product.id,
                                    quantity: (item.quantity - step).clamp(0, 9999),
                                  ),
                                ),
                            onDismiss: () => context.read<CartBloc>().add(
                                  CartProductRemoved(productId: item.product.id),
                                ),
                          );
                        },
                      ),
              ),
              // Summary + Pay
              if (!state.isEmpty) ...[
                const Divider(height: 1),
                _CartSummary(state: state),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDismiss,
  });

  final String productId;
  final String name;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final ValueChanged<int> onIncrement;
  final ValueChanged<int> onDecrement;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(productId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: theme.colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDismiss(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Product info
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
                    '€${unitPrice.toStringAsFixed(2)} × $quantity = €${lineTotal.toStringAsFixed(2)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Quantity stepper
            QuantityStepper(
              quantity: quantity,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.state});

  final CartState state;

  String _ivaLabel(IvaType type) => switch (type) {
        IvaType.general => 'IVA 21%',
        IvaType.reducido => 'IVA 10%',
        IvaType.superreducido => 'IVA 4%',
        IvaType.exento => 'Exento',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Subtotal
          _SummaryRow(
            label: 'Subtotal',
            value: '€${state.subtotal.toStringAsFixed(2)}',
          ),
          // Tax breakdown
          ...state.taxBreakdown.entries.map(
            (e) => _SummaryRow(
              label: _ivaLabel(e.key),
              value: '€${e.value.toStringAsFixed(2)}',
            ),
          ),
          const Divider(),
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '€${state.total.toStringAsFixed(2)}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Pay button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: state.isProcessing
                  ? null
                  : () => context.read<CartBloc>().add(const CartCheckoutPressed()),
              icon: state.isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.payment),
              label: Text(
                state.isProcessing ? 'Processing...' : 'Pay €${state.total.toStringAsFixed(2)}',
              ),
            ),
          ),
          if (state.checkoutError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                state.checkoutError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          )),
          Text(value, style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          )),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Verify no analysis errors**

Run: `dart analyze lib/features/feature_pos/presentation/widgets/cart_panel.dart`
Expected: No issues found

- [ ] **Step 3: Commit**

```bash
git add lib/features/feature_pos/presentation/widgets/cart_panel.dart
git commit -m "feat(pos): add CartPanel widget with summary and pay button"
```

---

## Task 6: PosPage (main screen composing everything)

**Files:**
- Create: `lib/features/feature_pos/presentation/pages/pos_page.dart`

- [ ] **Step 1: Create PosPage**

Two-panel layout: left (products) takes ~60% width, right (cart) takes ~40%.

```dart
// pos_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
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
```

- [ ] **Step 2: Verify no analysis errors**

Run: `dart analyze lib/features/feature_pos/presentation/pages/pos_page.dart`
Expected: No issues found

- [ ] **Step 3: Commit**

```bash
git add lib/features/feature_pos/presentation/pages/pos_page.dart
git commit -m "feat(pos): add PosPage with two-panel layout"
```

---

## Task 7: DI registration and routes

**Files:**
- Create: `lib/features/feature_pos/di/pos_injection.dart`
- Create: `lib/features/feature_pos/routes/pos_routes.dart`
- Modify: `lib/app/di/injection.dart`

- [ ] **Step 1: Create POS DI registration**

```dart
// pos_injection.dart
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';

/// Registers POS feature dependencies.
///
/// CartBloc depends on IssueInvoiceUseCase, which is already registered
/// by the invoice feature. No new data-layer dependencies needed.
void registerPosFeature(GetIt sl) {
  sl.registerFactory(
    () => CartBloc(issueInvoiceUseCase: sl()),
  );
}
```

- [ ] **Step 2: Create POS routes**

```dart
// pos_routes.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_event.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/bloc/cart_bloc.dart';
import 'package:mollar_tpv/features/feature_pos/presentation/pages/pos_page.dart';

abstract final class PosRoutes {
  static const String basePath = '/';
  static const String posName = 'pos';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: posName,
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => GetIt.instance<CategoryBloc>()
                    ..add(const CategoriesLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<ProductBloc>()
                    ..add(const ProductsLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<CartBloc>(),
                ),
              ],
              child: const PosPage(),
            );
          },
        ),
      ];
}
```

- [ ] **Step 3: Register POS feature in injection.dart**

Modify `lib/app/di/injection.dart`:
- Add import: `import 'package:mollar_tpv/features/feature_pos/di/pos_injection.dart';`
- Add call: `registerPosFeature(sl);` after invoice and catalog registrations

- [ ] **Step 4: Verify no analysis errors**

Run: `dart analyze lib/features/feature_pos/di/ lib/features/feature_pos/routes/ lib/app/di/injection.dart`
Expected: No issues found

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_pos/ lib/app/di/injection.dart
git commit -m "feat(pos): add DI registration and route definitions"
```

---

## Task 8: Wire up router and navigation, remove old invoice screen

**Files:**
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/app/scaffold/navigation_config.dart`
- Modify: `lib/features/feature_invoice/routes/invoice_routes.dart`
- Modify: `lib/features/feature_invoice/di/invoice_injection.dart`
- Delete: `lib/features/feature_invoice/presentation/pages/issue_invoice_page.dart`
- Delete: `lib/features/feature_invoice/presentation/bloc/invoice_bloc.dart`
- Delete: `lib/features/feature_invoice/presentation/bloc/invoice_event.dart`
- Delete: `lib/features/feature_invoice/presentation/bloc/invoice_state.dart`
- Delete: `lib/features/feature_invoice/presentation/bloc/invoice_event.freezed.dart`
- Delete: `lib/features/feature_invoice/presentation/bloc/invoice_state.freezed.dart`

- [ ] **Step 1: Update app_router.dart**

Add POS routes import and change initial location:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_catalog/routes/catalog_routes.dart';
import 'package:mollar_tpv/features/feature_invoice/routes/invoice_routes.dart';
import 'package:mollar_tpv/features/feature_pos/routes/pos_routes.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: PosRoutes.basePath,
    routes: [
      // --- Feature: POS (main screen) ---
      ...PosRoutes.routes,

      // --- Feature: Invoice (history only) ---
      ...InvoiceRoutes.routes,

      // --- Feature: Catalog ---
      ...CatalogRoutes.routes,

      // --- Settings (placeholder) ---
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) {
          return const Scaffold(
            body: Center(child: Text('Settings (Coming Soon)')),
          );
        },
      ),
    ],
  );
}
```

- [ ] **Step 2: Update navigation_config.dart**

Replace the 4 nav items — POS replaces Invoice, History becomes top-level:

```dart
import 'package:flutter/material.dart';

class SideRailItem {
  const SideRailItem({
    required this.label,
    required this.icon,
    required this.routeName,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String routeName;
  final String route;
}

const List<SideRailItem> navigationItems = [
  SideRailItem(
    label: 'POS',
    icon: Icons.point_of_sale,
    routeName: 'pos',
    route: '/',
  ),
  SideRailItem(
    label: 'Catalog',
    icon: Icons.inventory_2,
    routeName: 'catalog',
    route: '/catalog',
  ),
  SideRailItem(
    label: 'History',
    icon: Icons.history,
    routeName: 'invoice_history',
    route: '/history',
  ),
  SideRailItem(
    label: 'Settings',
    icon: Icons.settings,
    routeName: 'settings',
    route: '/settings',
  ),
];
```

- [ ] **Step 3: Restructure invoice routes — history becomes top-level**

Update `invoice_routes.dart` to only expose history at `/history`:

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_detail_page.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_list_page.dart';

abstract final class InvoiceRoutes {
  static const String basePath = '/history';
  static const String invoiceHistoryName = 'invoice_history';
  static const String invoiceDetailName = 'invoice_detail';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: invoiceHistoryName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => GetIt.instance<InvoiceListBloc>()
                ..add(const FetchInvoicesEvent()),
              child: const InvoiceListPage(),
            );
          },
          routes: [
            GoRoute(
              path: ':id',
              name: invoiceDetailName,
              builder: (context, state) {
                final invoiceId = state.pathParameters['id']!;
                return BlocProvider(
                  create: (_) => GetIt.instance<InvoiceDetailBloc>()
                    ..add(FetchInvoiceEvent(invoiceId)),
                  child: InvoiceDetailPage(invoiceId: invoiceId),
                );
              },
            ),
          ],
        ),
      ];
}
```

- [ ] **Step 4: Remove InvoiceBloc from invoice DI**

Update `invoice_injection.dart` — remove `InvoiceBloc` registration (keep `IssueInvoiceUseCase` since CartBloc uses it):

```dart
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/features/feature_invoice/data/datasources/invoice_dao.dart';
import 'package:mollar_tpv/features/feature_invoice/data/repositories/invoice_repository_impl.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/export_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/void_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';

void registerInvoiceFeature(GetIt sl) {
  sl
    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => InvoiceListBloc(getInvoicesUseCase: sl()),
    )
    ..registerFactory(
      () => InvoiceDetailBloc(
        getInvoice: sl(),
        voidInvoice: sl(),
        exportInvoice: sl(),
      ),
    )
    // --- Use Cases ---
    ..registerLazySingleton(() => IssueInvoiceUseCase(sl()))
    ..registerLazySingleton(() => GetInvoicesUseCase(sl()))
    ..registerLazySingleton(() => GetInvoiceUseCase(sl()))
    ..registerLazySingleton(() => VoidInvoiceUseCase(sl()))
    ..registerLazySingleton(() => ExportInvoiceUseCase(sl()))
    // --- Repository ---
    ..registerLazySingleton<InvoiceRepository>(
      () => InvoiceRepositoryImpl(invoiceDao: sl()),
    )
    // --- DAO ---
    ..registerLazySingleton(() => InvoiceDao(sl()));
}
```

- [ ] **Step 5: Delete old invoice screen files**

```bash
rm lib/features/feature_invoice/presentation/pages/issue_invoice_page.dart
rm lib/features/feature_invoice/presentation/pages/issue_invoice_page_preview.dart
rm lib/features/feature_invoice/presentation/bloc/invoice_bloc.dart
rm lib/features/feature_invoice/presentation/bloc/invoice_event.dart
rm lib/features/feature_invoice/presentation/bloc/invoice_state.dart
rm lib/features/feature_invoice/presentation/bloc/invoice_event.freezed.dart
rm lib/features/feature_invoice/presentation/bloc/invoice_state.freezed.dart
```

- [ ] **Step 6: Fix invoice_list_page.dart route reference**

In `lib/features/feature_invoice/presentation/pages/invoice_list_page.dart`, change:
```dart
// Old:
context.goNamed('issue_invoice')
// New:
context.goNamed('pos')
```

- [ ] **Step 7: Fix side rail _isActive for root `/` route**

In `lib/core/design_system/organisms/mollar_side_rail.dart`, update `_isActive`:
```dart
bool _isActive(SideRailItem item) {
  // Special case: root route '/' only matches exactly.
  if (item.route == '/') return currentLocation == '/';

  final isMatch = currentLocation == item.route ||
      currentLocation.startsWith('${item.route}/');
  if (!isMatch) return false;

  return !items.any((other) =>
      other != item &&
      other.route.length > item.route.length &&
      (currentLocation == other.route ||
          currentLocation.startsWith('${other.route}/')));
}
```

- [ ] **Step 8: Run full analysis**

Run: `dart analyze lib/`
Expected: No issues found

- [ ] **Step 9: Run all existing tests**

Run: `flutter test`
Expected: All pass (existing invoice_bloc tests will need removal — see step 10)

- [ ] **Step 10: Delete old InvoiceBloc tests if they exist**

```bash
find test -name "*invoice_bloc*" -not -name "*list*" -not -name "*detail*" | xargs rm -f
```

- [ ] **Step 11: Run tests again**

Run: `flutter test`
Expected: All pass

- [ ] **Step 12: Commit**

```bash
git add lib/features/feature_pos/ lib/app/ lib/features/feature_invoice/ lib/core/design_system/organisms/mollar_side_rail.dart test/
git commit -m "feat(pos): wire up router, navigation, remove old invoice screen

Replace IssueInvoicePage with POS main screen. History now at /history.
InvoiceBloc removed — CartBloc uses IssueInvoiceUseCase directly."
```

---

## Task 9: Smoke test the full flow

- [ ] **Step 1: Launch the app**

Run: `flutter run -d macos`

- [ ] **Step 2: Verify navigation**

- POS screen is the initial screen (shows category chips + empty product grid + empty cart)
- Side rail shows: POS, Catalog, History, Settings
- Clicking each nav item navigates correctly
- POS item is highlighted when on `/`

- [ ] **Step 3: Verify POS flow**

- Go to Catalog → create a category → create a product in that category
- Go to POS → category chip bar shows the category + "Todos" + "Sin categoría"
- Tap a product → it appears in the cart with qty 1
- Tap again → qty increments to 2
- Use +/- buttons → quantity changes
- Long-press + → quantity accelerates
- Swipe a cart item → it's removed
- Totals update correctly
- Tap "Pay" → invoice is issued, cart clears, snackbar shows
- Go to History → the invoice appears

- [ ] **Step 4: Commit any fixes from smoke testing**

---

## Summary

| Task | Description | New files | Modified files |
|------|-------------|-----------|----------------|
| 1 | CartItem entity | 1 | 0 |
| 2 | CartBloc + tests | 3 + 1 test | 0 |
| 3 | QuantityStepper + test | 1 + 1 test | 0 |
| 4 | CategoryChipBar + ProductGrid | 2 | 0 |
| 5 | CartPanel | 1 | 0 |
| 6 | PosPage | 1 | 0 |
| 7 | DI + Routes | 2 | 1 |
| 8 | Wiring + cleanup | 0 | 6 + 7 deletions |
| 9 | Smoke test | 0 | 0 |
