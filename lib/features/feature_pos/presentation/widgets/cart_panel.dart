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
                    Expanded(
                      child: Text(
                        'Current Order',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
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
