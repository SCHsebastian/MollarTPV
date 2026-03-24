import 'dart:async';

import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/bloc/cart_state.dart';
import 'package:feature_pos/src/presentation/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

Future<void> _navigateToClientPicker(BuildContext context) async {
  final result = await GoRouter.of(context).push<Client>(
    '/clients/select',
  );
  if (!context.mounted) return;
  if (result != null) {
    context
        .read<CartBloc>()
        .add(CartClientSelected(clientId: result.id));
  } else {
    context
        .read<CartBloc>()
        .add(const CartClientSelectionCancelled());
  }
}

/// Right-side panel displaying the current cart, totals, and pay button.
class CartPanel extends StatelessWidget {
  const CartPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<CartBloc, CartState>(
      listenWhen: (prev, curr) =>
          (curr.checkoutInvoiceId != null &&
              prev.checkoutInvoiceId == null) ||
          (curr.navigateToClientPicker &&
              !prev.navigateToClientPicker) ||
          (curr.showPaymentSheet && !prev.showPaymentSheet),
      listener: (context, state) {
        if (state.checkoutInvoiceId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.posInvoiceSuccess),
            ),
          );
        }
        if (state.navigateToClientPicker) {
          unawaited(_navigateToClientPicker(context));
        }
        // NOTE: showPaymentSheet is intentionally NOT handled here.
        // feature_pos cannot import feature_invoice (architecture rule).
        // The app layer (app_router.dart / PosPage wrapper) must listen
        // for state.showPaymentSheet and call PaymentBottomSheet.show,
        // then dispatch CartPaymentConfirmed or CartPaymentDismissed.
      },
      builder: (context, state) {
        return Container(
          color: theme.colorScheme.surfaceContainerLow,
          child: Column(
            children: [
              // Header with order selector
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Row(
                  children: [
                    // Order selector
                    Expanded(
                      child: _OrderSelector(state: state),
                    ),
                    // New order button
                    IconButton(
                      onPressed: () => context
                          .read<CartBloc>()
                          .add(const CartNewOrder()),
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: context.l10n.posNewOrder,
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                    ),
                    // Delete order (when 2+) or Clear items (when single)
                    if (state.orders.length > 1)
                      IconButton(
                        onPressed: () => context
                            .read<CartBloc>()
                            .add(CartOrderDeleted(
                              orderId: state.activeOrderId,
                            )),
                        icon: const Icon(Icons.close),
                        tooltip: context.l10n.posDeleteOrder,
                        iconSize: 20,
                        visualDensity: VisualDensity.compact,
                      )
                    else if (!state.isEmpty)
                      IconButton(
                        onPressed: () => context
                            .read<CartBloc>()
                            .add(const CartCleared()),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: context.l10n.posClearOrder,
                        iconSize: 20,
                        visualDensity: VisualDensity.compact,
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
                              context.l10n.posEmptyCart,
                              style:
                                  theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding:
                            const EdgeInsets.symmetric(vertical: 8),
                        itemCount: state.items.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          return _CartItemRow(
                            productId: item.product.id,
                            name: item.product.name,
                            unitPrice: item.product.pvp,
                            quantity: item.quantity,
                            lineTotal: item.lineTotal,
                            onIncrement: (step) =>
                                context.read<CartBloc>().add(
                                      CartQuantitySet(
                                        productId: item.product.id,
                                        quantity: item.quantity + step,
                                      ),
                                    ),
                            onDecrement: (step) =>
                                context.read<CartBloc>().add(
                                      CartQuantitySet(
                                        productId: item.product.id,
                                        quantity: (item.quantity - step)
                                            .clamp(0, 9999),
                                      ),
                                    ),
                            onDismiss: () =>
                                context.read<CartBloc>().add(
                                      CartProductRemoved(
                                        productId: item.product.id,
                                      ),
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
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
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

  String _ivaLabel(BuildContext context, IvaType type) => switch (type) {
        IvaType.general => context.l10n.ivaGeneral21,
        IvaType.reducido => context.l10n.ivaReducido10,
        IvaType.superreducido => context.l10n.ivaSuperreducido4,
        IvaType.exento => context.l10n.ivaExento,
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
            label: context.l10n.posSubtotal,
            value: '€${state.subtotal.toStringAsFixed(2)}',
          ),
          // Tax breakdown
          ...state.taxBreakdown.entries.map(
            (e) => _SummaryRow(
              label: _ivaLabel(context, e.key),
              value: '€${e.value.toStringAsFixed(2)}',
            ),
          ),
          const Divider(),
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.posTotal,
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
          // Factura completa button
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: state.isProcessing
                  ? null
                  : () => context
                      .read<CartBloc>()
                      .add(const CartFacturaCompletaPressed()),
              icon: const Icon(Icons.description_outlined),
              label: Text(context.l10n.posCheckoutF1),
            ),
          ),
          const SizedBox(height: 4),
          // Pay button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: state.isProcessing
                  ? null
                  : () => context
                      .read<CartBloc>()
                      .add(const CartCheckoutPressed()),
              icon: state.isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.payment),
              label: Text(
                state.isProcessing
                    ? context.l10n.posProcessing
                    : context.l10n.posPayAmount(
                        state.total.toStringAsFixed(2),
                      ),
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

/// Dropdown (or single label) to switch between pending orders.
class _OrderSelector extends StatelessWidget {
  const _OrderSelector({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allOrderIds = state.orders.keys.toList()..sort();

    // Single order — just show the label, no dropdown.
    if (allOrderIds.length <= 1) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            context.l10n.posOrderLabel(
              state.activeOrderId.toString(),
            ),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    // Multiple orders — show dropdown.
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: state.activeOrderId,
        isDense: true,
        icon: const Icon(Icons.arrow_drop_down, size: 20),
        items: allOrderIds.map((id) {
          final itemCount = state.orders[id]?.length ?? 0;
          final label = itemCount > 0
              ? context.l10n.posOrderLabelWithCount(
                  id.toString(),
                  itemCount.toString(),
                )
              : '${context.l10n.posOrderLabel(id.toString())}'
                  ' ${context.l10n.posOrderEmpty}';
          return DropdownMenuItem(
            value: id,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 18,
                  color: id == state.activeOrderId
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: id == state.activeOrderId
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (id) {
          if (id != null) {
            context
                .read<CartBloc>()
                .add(CartOrderSwitched(orderId: id));
          }
        },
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
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
