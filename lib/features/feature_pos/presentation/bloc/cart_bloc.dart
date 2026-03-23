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

  void _onProductAdded(
    CartProductAdded event,
    Emitter<CartState> emit,
  ) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((i) => i.product.id == event.product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    } else {
      items.add(CartItem(product: event.product, quantity: 1));
    }
    emit(state.copyWith(
      items: items,
      checkoutError: null,
      checkoutInvoiceId: null,
    ));
  }

  void _onProductDecremented(
    CartProductDecremented event,
    Emitter<CartState> emit,
  ) {
    final items = List<CartItem>.of(state.items);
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

  void _onQuantitySet(
    CartQuantitySet event,
    Emitter<CartState> emit,
  ) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((i) => i.product.id == event.productId);
    if (index < 0) return;
    if (event.quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: event.quantity);
    }
    emit(state.copyWith(items: items));
  }

  void _onProductRemoved(
    CartProductRemoved event,
    Emitter<CartState> emit,
  ) {
    final items =
        state.items.where((i) => i.product.id != event.productId).toList();
    emit(state.copyWith(items: items));
  }

  void _onCleared(CartCleared event, Emitter<CartState> emit) {
    emit(const CartState());
  }

  Future<void> _onCheckout(
    CartCheckoutPressed event,
    Emitter<CartState> emit,
  ) async {
    if (state.isEmpty) return;
    emit(state.copyWith(isProcessing: true, checkoutError: null));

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

    final result = await _issueInvoice(
      IssueInvoiceParams(lineItems: lineItems),
    );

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
