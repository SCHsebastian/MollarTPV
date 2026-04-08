import 'package:equatable/equatable.dart';
import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:mollar_core/mollar_core.dart';

enum CartStatus { initial, loading, success, failure }

class CartState extends Equatable {
  const CartState({
    this.orders = const {1: <CartItem>[]},
    this.activeOrderId = 1,
    this.nextOrderId = 2,
    this.status = CartStatus.initial,
    this.checkoutError,
    this.checkoutInvoiceId,
    this.navigateToClientPicker = false,
    this.f1Required = false,
    this.showPaymentSheet = false,
    this.checkoutChange = 0.0,
    this.pendingClientId,
  });

  final Map<int, List<CartItem>> orders;
  final int activeOrderId;
  final int nextOrderId;
  final CartStatus status;
  final String? checkoutError;
  final String? checkoutInvoiceId;
  final bool navigateToClientPicker;
  final bool f1Required;
  final bool showPaymentSheet;
  final double checkoutChange;
  final String? pendingClientId;

  bool get isLoading => status == CartStatus.loading;

  List<CartItem> get items => orders[activeOrderId] ?? const [];

  List<int> get pendingOrderIds =>
      orders.entries
          .where((e) => e.value.isNotEmpty)
          .map((e) => e.key)
          .toList()
        ..sort();

  int get totalItems => items.fold<int>(0, (sum, i) => sum + i.quantity);

  Money get subtotal {
    return items.fold<Money>(
      Money.zero,
      (sum, item) => sum + (item.lineTotal - item.taxAmount),
    );
  }

  Money get totalTax =>
      items.fold<Money>(Money.zero, (sum, i) => sum + i.taxAmount);

  Money get total =>
      items.fold<Money>(Money.zero, (sum, i) => sum + i.lineTotal);

  Map<IvaType, Money> get taxBreakdown {
    final map = <IvaType, Money>{};
    for (final item in items) {
      map.update(
        item.ivaType,
        (existing) => existing + item.taxAmount,
        ifAbsent: () => item.taxAmount,
      );
    }
    return map;
  }

  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    Map<int, List<CartItem>>? orders,
    int? activeOrderId,
    int? nextOrderId,
    CartStatus? status,
    String? Function()? checkoutError,
    String? Function()? checkoutInvoiceId,
    bool? navigateToClientPicker,
    bool? f1Required,
    bool? showPaymentSheet,
    double? checkoutChange,
    String? Function()? pendingClientId,
  }) {
    return CartState(
      orders: orders ?? this.orders,
      activeOrderId: activeOrderId ?? this.activeOrderId,
      nextOrderId: nextOrderId ?? this.nextOrderId,
      status: status ?? this.status,
      checkoutError:
          checkoutError != null ? checkoutError() : this.checkoutError,
      checkoutInvoiceId: checkoutInvoiceId != null
          ? checkoutInvoiceId()
          : this.checkoutInvoiceId,
      navigateToClientPicker:
          navigateToClientPicker ?? this.navigateToClientPicker,
      f1Required: f1Required ?? this.f1Required,
      showPaymentSheet: showPaymentSheet ?? this.showPaymentSheet,
      checkoutChange: checkoutChange ?? this.checkoutChange,
      pendingClientId:
          pendingClientId != null ? pendingClientId() : this.pendingClientId,
    );
  }

  @override
  List<Object?> get props => [
        orders,
        activeOrderId,
        nextOrderId,
        status,
        checkoutError,
        checkoutInvoiceId,
        navigateToClientPicker,
        f1Required,
        showPaymentSheet,
        checkoutChange,
        pendingClientId,
      ];
}
