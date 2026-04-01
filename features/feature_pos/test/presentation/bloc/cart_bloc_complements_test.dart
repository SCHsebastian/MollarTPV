import 'package:bloc_test/bloc_test.dart';
import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/bloc/cart_state.dart';
import 'package:flutter_test/flutter_test.dart';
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

  final product = Product(
    id: 'p1',
    name: ProductName.fromTrusted('Cafe con leche'),
    ticketName: 'Cafe',
    pvp: Money.fromTrusted(2),
    ivaType: IvaType.reducido,
    categoryId: 'cat1',
  );

  final complement1 = Complement(
    id: 'comp1',
    name: ComplementName.fromTrusted('Leche de avena'),
    ticketName: 'Avena',
    price: Money.fromTrusted(0.30),
    categoryId: 'cat1',
    sortOrder: 0,
  );

  final complement2 = Complement(
    id: 'comp2',
    name: ComplementName.fromTrusted('Shot extra'),
    ticketName: 'Shot',
    price: Money.fromTrusted(0.40),
    categoryId: 'cat1',
    sortOrder: 1,
  );

  setUp(() {
    mockProcessSale = MockProcessSaleUseCase();
    bloc = CartBloc(processSaleUseCase: mockProcessSale);
  });

  tearDown(() => bloc.close());

  group('addProductWithComplements', () {
    blocTest<CartBloc, CartState>(
      'adds product with complements as new group with qty=1',
      build: () => bloc,
      act: (b) => b.add(CartProductWithComplementsAdded(
        product: product,
        complements: [complement1, complement2],
      )),
      expect: () => [
        _stateWith([
          CartItem(
            product: product,
            quantity: 1,
            complements: [complement1, complement2],
          ),
        ]),
      ],
    );

    blocTest<CartBloc, CartState>(
      'always creates new group even if same product already in cart',
      build: () => bloc,
      seed: () => _stateWith([
        CartItem(product: product, quantity: 2),
      ]),
      act: (b) => b.add(CartProductWithComplementsAdded(
        product: product,
        complements: [complement1],
      )),
      expect: () => [
        _stateWith([
          CartItem(product: product, quantity: 2),
          CartItem(
            product: product,
            quantity: 1,
            complements: [complement1],
          ),
        ]),
      ],
    );
  });

  group('addAdHocItem', () {
    blocTest<CartBloc, CartState>(
      'adds ad-hoc item with name, price, and IVA type',
      build: () => bloc,
      act: (b) => b.add(CartAdHocItemAdded(
        name: 'Custom service',
        price: Money.fromTrusted(15),
        ivaType: IvaType.general,
      )),
      expect: () => [
        _stateWith([
          CartItem(
            adHocName: 'Custom service',
            adHocPrice: Money.fromTrusted(15),
            adHocIvaType: IvaType.general,
            quantity: 1,
          ),
        ]),
      ],
    );

    test('ad-hoc CartItem has isAdHoc true and displayName returns the name',
        () {
      final item = CartItem(
        adHocName: 'Custom service',
        adHocPrice: Money.fromTrusted(15),
        adHocIvaType: IvaType.general,
        quantity: 1,
      );
      expect(item.isAdHoc, isTrue);
      expect(item.displayName, 'Custom service');
    });
  });

  group('removeComplement', () {
    blocTest<CartBloc, CartState>(
      'removes a specific complement from a cart item by index',
      build: () => bloc,
      seed: () => _stateWith([
        CartItem(
          product: product,
          quantity: 1,
          complements: [complement1, complement2],
        ),
      ]),
      act: (b) => b.add(const CartComplementRemoved(
        cartIndex: 0,
        complementId: 'comp1',
      )),
      expect: () => [
        _stateWith([
          CartItem(
            product: product,
            quantity: 1,
            complements: [complement2],
          ),
        ]),
      ],
    );
  });

  group('incrementItemAtIndex', () {
    blocTest<CartBloc, CartState>(
      'increments whole group qty, complements stay',
      build: () => bloc,
      seed: () => _stateWith([
        CartItem(
          product: product,
          quantity: 1,
          complements: [complement1, complement2],
        ),
      ]),
      act: (b) => b.add(const CartItemAtIndexIncremented(
        cartIndex: 0,
        step: 1,
      )),
      expect: () => [
        _stateWith([
          CartItem(
            product: product,
            quantity: 2,
            complements: [complement1, complement2],
          ),
        ]),
      ],
    );
  });

  group('decrementItemAtIndex', () {
    blocTest<CartBloc, CartState>(
      'removes item when qty reaches 0',
      build: () => bloc,
      seed: () => _stateWith([
        CartItem(
          product: product,
          quantity: 1,
          complements: [complement1],
        ),
      ]),
      act: (b) => b.add(const CartItemAtIndexDecremented(
        cartIndex: 0,
        step: 1,
      )),
      expect: () => [
        _stateWith([]),
      ],
    );
  });

  group('CartItem computed properties', () {
    test('lineTotal includes complements: (2.00 + 0.30 + 0.40) * 2 = 5.40',
        () {
      final item = CartItem(
        product: product,
        quantity: 2,
        complements: [complement1, complement2],
      );
      expect(item.lineTotal.value, closeTo(5.40, 0.001));
    });

    test('ad-hoc item computes lineTotal correctly', () {
      final item = CartItem(
        adHocName: 'Service',
        adHocPrice: Money.fromTrusted(10),
        adHocIvaType: IvaType.general,
        quantity: 3,
      );
      expect(item.lineTotal.value, closeTo(30.00, 0.001));
      expect(item.unitPrice.value, closeTo(10.00, 0.001));
      expect(item.ivaType, IvaType.general);
    });

    test('priceOverride replaces product pvp', () {
      final item = CartItem(
        product: product,
        quantity: 1,
        priceOverride: Money.fromTrusted(5),
      );
      expect(item.unitPrice.value, closeTo(5.00, 0.001));
      expect(item.lineTotal.value, closeTo(5.00, 0.001));
    });

    test('deduplicationKey is null when complements present', () {
      final item = CartItem(
        product: product,
        quantity: 1,
        complements: [complement1],
      );
      expect(item.deduplicationKey, isNull);
    });

    test('deduplicationKey is productId when no complements', () {
      final item = CartItem(
        product: product,
        quantity: 1,
      );
      expect(item.deduplicationKey, 'p1');
    });
  });
}
