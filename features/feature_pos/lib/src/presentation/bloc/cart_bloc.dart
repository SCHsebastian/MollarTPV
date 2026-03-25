import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/bloc/cart_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({required ProcessSaleUseCase processSaleUseCase})
      : _processSale = processSaleUseCase,
        super(const CartState()) {
    on<CartProductAdded>(_onProductAdded);
    on<CartProductDecremented>(_onProductDecremented);
    on<CartQuantitySet>(_onQuantitySet);
    on<CartProductRemoved>(_onProductRemoved);
    on<CartCleared>(_onCleared);
    on<CartCheckoutPressed>(_onCheckout);
    on<CartNewOrder>(_onNewOrder);
    on<CartOrderSwitched>(_onSwitchOrder);
    on<CartOrderDeleted>(_onDeleteOrder);
    on<CartFacturaCompletaPressed>(_onFacturaCompleta);
    on<CartClientSelected>(_onClientSelected);
    on<CartClientSelectionCancelled>(_onClientSelectionCancelled);
    on<CartPaymentConfirmed>(_onPaymentConfirmed);
    on<CartPaymentDismissed>(_onPaymentDismissed);
  }

  final ProcessSaleUseCase _processSale;

  /// Returns a new orders map with [items] set for the active order.
  Map<int, List<CartItem>> _updatedOrders(List<CartItem> items) {
    return {...state.orders, state.activeOrderId: items};
  }

  void _onProductAdded(
    CartProductAdded event,
    Emitter<CartState> emit,
  ) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere(
      (i) => i.product.id == event.product.id,
    );
    if (index >= 0) {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + 1,
      );
    } else {
      items.add(CartItem(product: event.product, quantity: 1));
    }
    emit(state.copyWith(
      orders: _updatedOrders(items),
      checkoutError: null,
      checkoutInvoiceId: null,
    ));
  }

  void _onProductDecremented(
    CartProductDecremented event,
    Emitter<CartState> emit,
  ) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere(
      (i) => i.product.id == event.productId,
    );
    if (index < 0) return;
    final current = items[index];
    if (current.quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index] = current.copyWith(
        quantity: current.quantity - 1,
      );
    }
    emit(state.copyWith(orders: _updatedOrders(items)));
  }

  void _onQuantitySet(
    CartQuantitySet event,
    Emitter<CartState> emit,
  ) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere(
      (i) => i.product.id == event.productId,
    );
    if (index < 0) return;
    if (event.quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(
        quantity: event.quantity,
      );
    }
    emit(state.copyWith(orders: _updatedOrders(items)));
  }

  void _onProductRemoved(
    CartProductRemoved event,
    Emitter<CartState> emit,
  ) {
    final items = state.items
        .where((i) => i.product.id != event.productId)
        .toList();
    emit(state.copyWith(orders: _updatedOrders(items)));
  }

  void _onCleared(CartCleared event, Emitter<CartState> emit) {
    // Clear only the active order's items.
    emit(state.copyWith(orders: _updatedOrders([])));
  }

  Future<void> _onCheckout(
    CartCheckoutPressed event,
    Emitter<CartState> emit,
  ) async {
    if (state.isEmpty) return;

    // Check if F1 is required (total > 3,000€).
    if (state.total > 3000) {
      emit(state.copyWith(
        navigateToClientPicker: true,
        f1Required: true,
        checkoutError: null,
      ));
      return;
    }

    // Show payment bottom sheet for F2 checkout.
    emit(state.copyWith(
      showPaymentSheet: true,
      checkoutError: null,
      checkoutInvoiceId: null,
    ));
  }

  void _onFacturaCompleta(
    CartFacturaCompletaPressed event,
    Emitter<CartState> emit,
  ) {
    if (state.isEmpty) return;
    emit(state.copyWith(
      navigateToClientPicker: true,
      f1Required: false,
      checkoutError: null,
    ));
  }

  Future<void> _onClientSelected(
    CartClientSelected event,
    Emitter<CartState> emit,
  ) async {
    // Store the client ID and open the payment sheet.
    emit(state.copyWith(
      navigateToClientPicker: false,
      pendingClientId: event.clientId,
      showPaymentSheet: true,
      checkoutError: null,
    ));
  }

  void _onClientSelectionCancelled(
    CartClientSelectionCancelled event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(
      navigateToClientPicker: false,
      checkoutError: state.f1Required
          ? 'El total supera 3.000 €. Se requiere un cliente para factura F1.'
          : null,
    ));
  }

  Future<void> _onPaymentConfirmed(
    CartPaymentConfirmed event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      showPaymentSheet: false,
      checkoutError: null,
    ));

    final lineItems = state.items
        .map(
          (item) => InvoiceLineItem(
            description: item.product.name,
            quantity: item.quantity,
            unitPrice: item.product.pvp,
            ivaType: item.product.ivaType,
            productId: item.product.id,
          ),
        )
        .toList();

    final invoiceType =
        state.pendingClientId != null ? InvoiceType.f1 : InvoiceType.f2;

    final result = await _processSale(ProcessSaleParams(
      lineItems: lineItems,
      invoiceType: invoiceType,
      payments: event.payments,
      clientId: state.pendingClientId,
    ));

    result.fold(
      (Failure failure) => emit(state.copyWith(
        isProcessing: false,
        checkoutError: failure.message,
      )),
      (SaleResult sale) {
        // Remove the paid order, switch to a fresh empty order.
        final orders = Map<int, List<CartItem>>.of(state.orders)
          ..remove(state.activeOrderId);
        final newId = state.nextOrderId;
        orders[newId] = [];
        emit(state.copyWith(
          orders: orders,
          activeOrderId: newId,
          nextOrderId: newId + 1,
          isProcessing: false,
          checkoutInvoiceId: sale.invoice.id,
          checkoutChange: sale.change,
          f1Required: false,
          pendingClientId: null,
        ));
      },
    );
  }

  void _onPaymentDismissed(
    CartPaymentDismissed event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(
      showPaymentSheet: false,
    ));
  }

  void _onNewOrder(CartNewOrder event, Emitter<CartState> emit) {
    // If an empty order already exists, switch to it instead.
    final existingEmpty = state.orders.entries
        .where((e) => e.value.isEmpty)
        .map((e) => e.key)
        .firstOrNull;
    if (existingEmpty != null) {
      emit(state.copyWith(
        activeOrderId: existingEmpty,
        checkoutError: null,
        checkoutInvoiceId: null,
      ));
      return;
    }

    final newId = state.nextOrderId;
    emit(state.copyWith(
      orders: {...state.orders, newId: []},
      activeOrderId: newId,
      nextOrderId: newId + 1,
      checkoutError: null,
      checkoutInvoiceId: null,
    ));
  }

  void _onSwitchOrder(
    CartOrderSwitched event,
    Emitter<CartState> emit,
  ) {
    if (!state.orders.containsKey(event.orderId)) return;
    emit(state.copyWith(
      activeOrderId: event.orderId,
      checkoutError: null,
      checkoutInvoiceId: null,
    ));
  }

  void _onDeleteOrder(
    CartOrderDeleted event,
    Emitter<CartState> emit,
  ) {
    if (!state.orders.containsKey(event.orderId)) return;
    final orders = Map<int, List<CartItem>>.of(state.orders)
      ..remove(event.orderId);

    // If we deleted the active order, switch to another or create new.
    var activeId = state.activeOrderId;
    var nextId = state.nextOrderId;
    if (event.orderId == activeId) {
      if (orders.isEmpty) {
        orders[nextId] = [];
        activeId = nextId;
        nextId++;
      } else {
        activeId = orders.keys.first;
      }
    }
    emit(state.copyWith(
      orders: orders,
      activeOrderId: activeId,
      nextOrderId: nextId,
    ));
  }
}
