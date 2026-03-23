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

  const testProduct = Product(
    id: 'p1',
    name: 'Coffee',
    ticketName: 'Coffee',
    pvp: 2.50,
    ivaType: IvaType.reducido,
  );

  const testProduct2 = Product(
    id: 'p2',
    name: 'Cake',
    ticketName: 'Cake',
    pvp: 4,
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
      act: (b) => b.add(const CartProductAdded(product: testProduct)),
      expect: () => [
        const CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'addProduct increments qty when product already in cart',
      build: () => bloc,
      seed: () => const CartState(
        items: [CartItem(product: testProduct, quantity: 2)],
      ),
      act: (b) => b.add(const CartProductAdded(product: testProduct)),
      expect: () => [
        const CartState(items: [CartItem(product: testProduct, quantity: 3)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'decrementProduct reduces qty by 1',
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 3)]),
      act: (b) => b.add(const CartProductDecremented(productId: 'p1')),
      expect: () => [
        const CartState(items: [CartItem(product: testProduct, quantity: 2)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'decrementProduct removes item when qty reaches 0',
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      act: (b) => b.add(const CartProductDecremented(productId: 'p1')),
      expect: () => [
        const CartState(),
      ],
    );

    blocTest<CartBloc, CartState>(
      'removeProduct removes the line entirely',
      build: () => bloc,
      seed: () => const CartState(items: [
        CartItem(product: testProduct, quantity: 5),
        CartItem(product: testProduct2, quantity: 2),
      ]),
      act: (b) => b.add(const CartProductRemoved(productId: 'p1')),
      expect: () => [
        const CartState(items: [CartItem(product: testProduct2, quantity: 2)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'cleared resets cart to empty',
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 3)]),
      act: (b) => b.add(const CartCleared()),
      expect: () => [const CartState()],
    );

    blocTest<CartBloc, CartState>(
      'setQuantity updates to exact value',
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 1)]),
      act: (b) => b.add(const CartQuantitySet(productId: 'p1', quantity: 10)),
      expect: () => [
        const CartState(items: [CartItem(product: testProduct, quantity: 10)]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'setQuantity to 0 removes the line',
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 5)]),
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
        registerFallbackValue(const IssueInvoiceParams(lineItems: []));
        when(() => mockIssueInvoice(any()))
            .thenAnswer((_) async => Right(invoiceResult));
      },
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 2)]),
      act: (b) => b.add(const CartCheckoutPressed()),
      expect: () => [
        isA<CartState>().having((s) => s.isProcessing, 'isProcessing', true),
        isA<CartState>()
            .having((s) => s.items, 'items', isEmpty)
            .having((s) => s.checkoutInvoiceId, 'invoiceId', 'inv-1')
            .having((s) => s.isProcessing, 'isProcessing', false),
      ],
    );

    blocTest<CartBloc, CartState>(
      'checkoutPressed emits error on failure',
      setUp: () {
        registerFallbackValue(const IssueInvoiceParams(lineItems: []));
        when(() => mockIssueInvoice(any()))
            .thenAnswer((_) async => const Left(CacheFailure('DB error')));
      },
      build: () => bloc,
      seed: () =>
          const CartState(items: [CartItem(product: testProduct, quantity: 1)]),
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
      expect: () => <CartState>[],
    );
  });

  group('CartState computed properties', () {
    test('total, subtotal, taxBreakdown are correct', () {
      const state = CartState(items: [
        CartItem(product: testProduct, quantity: 2),
        CartItem(product: testProduct2, quantity: 1),
      ]);

      expect(state.total, closeTo(9.00, 0.01));
      expect(state.totalItems, 3);
      expect(state.taxBreakdown.containsKey(IvaType.reducido), isTrue);
      expect(state.taxBreakdown.containsKey(IvaType.general), isTrue);
    });
  });
}
