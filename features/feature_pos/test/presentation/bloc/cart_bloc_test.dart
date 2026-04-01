import 'package:bloc_test/bloc_test.dart';
import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/bloc/cart_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockProcessSaleUseCase extends Mock implements ProcessSaleUseCase {}

/// Helper: creates a CartState with items in order #1 (the default).
CartState _stateWith(List<CartItem> items) =>
    CartState(orders: {1: items});

void main() {
  late MockProcessSaleUseCase mockProcessSale;
  late CartBloc bloc;

  final testProduct = Product(
    id: 'p1',
    name: ProductName.fromTrusted('Coffee'),
    ticketName: 'Coffee',
    pvp: Money.fromTrusted(2.50),
    ivaType: IvaType.reducido,
  );

  final testProduct2 = Product(
    id: 'p2',
    name: ProductName.fromTrusted('Cake'),
    ticketName: 'Cake',
    pvp: Money.fromTrusted(4),
    ivaType: IvaType.general,
  );

  setUp(() {
    mockProcessSale = MockProcessSaleUseCase();
    bloc = CartBloc(processSaleUseCase: mockProcessSale);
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
        _stateWith(
          [CartItem(product: testProduct, quantity: 1)],
        ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'addProduct increments qty when product already in cart',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 2)],
      ),
      act: (b) => b.add(CartProductAdded(product: testProduct)),
      expect: () => [
        _stateWith(
          [CartItem(product: testProduct, quantity: 3)],
        ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'decrementProduct reduces qty by 1',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 3)],
      ),
      act: (b) =>
          b.add(const CartProductDecremented(productId: 'p1')),
      expect: () => [
        _stateWith(
          [CartItem(product: testProduct, quantity: 2)],
        ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'decrementProduct removes item when qty reaches 0',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 1)],
      ),
      act: (b) =>
          b.add(const CartProductDecremented(productId: 'p1')),
      expect: () => [_stateWith([])],
    );

    blocTest<CartBloc, CartState>(
      'removeProduct removes the line entirely',
      build: () => bloc,
      seed: () => _stateWith([
        CartItem(product: testProduct, quantity: 5),
        CartItem(product: testProduct2, quantity: 2),
      ]),
      act: (b) =>
          b.add(const CartProductRemoved(productId: 'p1')),
      expect: () => [
        _stateWith(
          [CartItem(product: testProduct2, quantity: 2)],
        ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'cleared empties the active order',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 3)],
      ),
      act: (b) => b.add(const CartCleared()),
      expect: () => [_stateWith([])],
    );

    blocTest<CartBloc, CartState>(
      'setQuantity updates to exact value',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 1)],
      ),
      act: (b) => b.add(
        const CartQuantitySet(productId: 'p1', quantity: 10),
      ),
      expect: () => [
        _stateWith(
          [CartItem(product: testProduct, quantity: 10)],
        ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'setQuantity to 0 removes the line',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 5)],
      ),
      act: (b) => b.add(
        const CartQuantitySet(productId: 'p1', quantity: 0),
      ),
      expect: () => [_stateWith([])],
    );
  });

  group('multi-order', () {
    blocTest<CartBloc, CartState>(
      'newOrder creates a new empty order and switches to it',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 1)],
      ),
      act: (b) => b.add(const CartNewOrder()),
      expect: () => [
        isA<CartState>()
            .having((s) => s.activeOrderId, 'activeOrderId', 2)
            .having((s) => s.items, 'items', isEmpty)
            .having(
              (s) => s.orders[1],
              'order1 preserved',
              [CartItem(product: testProduct, quantity: 1)],
            ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'newOrder switches to existing empty order instead of creating',
      build: () => bloc,
      seed: () => CartState(
        orders: {
          1: [CartItem(product: testProduct, quantity: 1)],
          2: const [],
        },
        activeOrderId: 1,
        nextOrderId: 3,
      ),
      act: (b) => b.add(const CartNewOrder()),
      expect: () => [
        isA<CartState>()
            .having((s) => s.activeOrderId, 'activeOrderId', 2)
            .having((s) => s.nextOrderId, 'nextOrderId', 3)
            .having((s) => s.orders.length, 'still 2 orders', 2),
      ],
    );

    blocTest<CartBloc, CartState>(
      'switchOrder changes the active order',
      build: () => bloc,
      seed: () => CartState(
        orders: {
          1: [CartItem(product: testProduct, quantity: 1)],
          2: [CartItem(product: testProduct2, quantity: 3)],
        },
        activeOrderId: 1,
        nextOrderId: 3,
      ),
      act: (b) => b.add(const CartOrderSwitched(orderId: 2)),
      expect: () => [
        isA<CartState>()
            .having((s) => s.activeOrderId, 'activeOrderId', 2)
            .having((s) => s.items.length, 'items', 1)
            .having(
              (s) => s.items.first.product,
              'product',
              testProduct2,
            ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'deleteOrder removes order and switches if active',
      build: () => bloc,
      seed: () => CartState(
        orders: {
          1: [CartItem(product: testProduct, quantity: 1)],
          2: [CartItem(product: testProduct2, quantity: 3)],
        },
        activeOrderId: 1,
        nextOrderId: 3,
      ),
      act: (b) => b.add(const CartOrderDeleted(orderId: 1)),
      expect: () => [
        isA<CartState>()
            .having((s) => s.activeOrderId, 'activeOrderId', 2)
            .having(
              (s) => s.orders.containsKey(1),
              'order1 gone',
              false,
            ),
      ],
    );
  });

  group('checkout', () {
    final invoiceResult = Invoice(
      id: 'inv-1',
      seriesPrefix: InvoiceSeries.fromTrusted('A'),
      sequentialNumber: 1,
      invoiceType: InvoiceType.f2,
      lineItems: const [],
      taxBreakdowns: const [],
      totalAmount: Money.fromTrusted(0),
      totalTax: Money.fromTrusted(0),
      issuedAt: DateTime(2026, 3, 23),
      generatedAt: DateTime(2026, 3, 23),
      status: InvoiceStatus.issued,
    );

    final cashPayment = PaymentEntry(
      method: PaymentMethod.cash,
      amount: Money.fromTrusted(10),
    );

    // --- checkoutPressed (F2 path) ---

    blocTest<CartBloc, CartState>(
      'checkoutPressed emits showPaymentSheet: true (not isProcessing)',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 2)],
      ),
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => [
        isA<CartState>()
            .having((s) => s.showPaymentSheet, 'showPaymentSheet', true)
            .having((s) => s.isProcessing, 'isProcessing', false),
      ],
    );

    blocTest<CartBloc, CartState>(
      'checkoutPressed does nothing when cart is empty',
      build: () => bloc,
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => <CartState>[],
    );

    blocTest<CartBloc, CartState>(
      'checkoutPressed above 3000€ routes to client picker instead',
      build: () => bloc,
      seed: () => _stateWith(
        // 3001 × €1 pvp = €3001 total
        [
          CartItem(
            product: Product(
              id: 'exp',
              name: ProductName.fromTrusted('Expensive'),
              ticketName: 'Expensive',
              pvp: Money.fromTrusted(3001),
              ivaType: IvaType.general,
            ),
            quantity: 1,
          ),
        ],
      ),
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => [
        isA<CartState>()
            .having(
              (s) => s.navigateToClientPicker,
              'navigateToClientPicker',
              true,
            )
            .having((s) => s.f1Required, 'f1Required', true)
            .having((s) => s.showPaymentSheet, 'showPaymentSheet', false),
      ],
    );

    // --- paymentConfirmed ---

    blocTest<CartBloc, CartState>(
      'paymentConfirmed calls ProcessSaleUseCase and clears cart on success',
      setUp: () {
        registerFallbackValue(
          const ProcessSaleParams(
            lineItems: [],
            invoiceType: InvoiceType.f2,
            payments: [],
          ),
        );
        when(() => mockProcessSale(any<ProcessSaleParams>()))
            .thenAnswer(
          (_) async => Right<Failure, SaleResult>(
            SaleResult(invoice: invoiceResult, change: Money.fromTrusted(4.75)),
          ),
        );
      },
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 2)],
      ),
      act: (b) => b.add(
        CartPaymentConfirmed(payments: [cashPayment]),
      ),
      expect: () => [
        isA<CartState>()
            .having((s) => s.isProcessing, 'isProcessing', true)
            .having((s) => s.showPaymentSheet, 'showPaymentSheet', false),
        isA<CartState>()
            .having((s) => s.items, 'items', isEmpty)
            .having(
              (s) => s.checkoutInvoiceId,
              'invoiceId',
              'inv-1',
            )
            .having(
              (s) => s.checkoutChange,
              'change',
              closeTo(4.75, 0.001),
            )
            .having((s) => s.isProcessing, 'isProcessing', false)
            .having(
              (s) => s.orders.containsKey(1),
              'old order removed',
              false,
            ),
      ],
    );

    blocTest<CartBloc, CartState>(
      'paymentConfirmed emits checkoutError on failure',
      setUp: () {
        registerFallbackValue(
          const ProcessSaleParams(
            lineItems: [],
            invoiceType: InvoiceType.f2,
            payments: [],
          ),
        );
        when(() => mockProcessSale(any<ProcessSaleParams>())).thenAnswer(
          (_) async =>
              const Left<Failure, SaleResult>(CacheFailure('DB error')),
        );
      },
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 1)],
      ),
      act: (b) => b.add(
        CartPaymentConfirmed(payments: [cashPayment]),
      ),
      expect: () => [
        isA<CartState>()
            .having((s) => s.isProcessing, 'isProcessing', true),
        isA<CartState>()
            .having((s) => s.checkoutError, 'error', 'DB error')
            .having((s) => s.isProcessing, 'isProcessing', false)
            .having((s) => s.items, 'items', isNotEmpty),
      ],
    );

    // --- paymentDismissed ---

    blocTest<CartBloc, CartState>(
      'paymentDismissed resets showPaymentSheet flag',
      build: () => bloc,
      seed: () => _stateWith(
        [CartItem(product: testProduct, quantity: 1)],
      ).copyWith(showPaymentSheet: true),
      act: (b) => b.add(const CartPaymentDismissed()),
      expect: () => [
        isA<CartState>()
            .having((s) => s.showPaymentSheet, 'showPaymentSheet', false),
      ],
    );
  });

  group('CartState computed properties', () {
    test('total, subtotal, taxBreakdown are correct', () {
      final state = _stateWith([
        CartItem(product: testProduct, quantity: 2),
        CartItem(product: testProduct2, quantity: 1),
      ]);

      expect(state.total.value, closeTo(9.00, 0.01));
      expect(state.totalItems, 3);
      expect(
        state.taxBreakdown.containsKey(IvaType.reducido),
        isTrue,
      );
      expect(
        state.taxBreakdown.containsKey(IvaType.general),
        isTrue,
      );
    });
  });
}
