import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_state.dart';

/// Full-screen invoice detail page used on mobile.
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
        listener: (context, state) {
          if (state is InvoiceDetailActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            InvoiceDetailInitial() ||
            InvoiceDetailLoading() =>
              const Center(child: CircularProgressIndicator()),
            InvoiceDetailLoaded(:final invoice) ||
            InvoiceDetailActionSuccess(:final invoice) =>
              _DetailBody(invoice: invoice),
            InvoiceDetailActionInProgress(:final invoice) => Stack(
                children: [
                  _DetailBody(invoice: invoice),
                  const Center(child: CircularProgressIndicator()),
                ],
              ),
            InvoiceDetailError(:final failure) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${failure.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<InvoiceDetailBloc>()
                          .add(FetchInvoiceEvent(invoiceId)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
          };
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Invoice ${invoice.id.substring(0, 8)}...',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Date: ${_formatDate(invoice.issuedAt)}'),
          Text('Status: ${invoice.status.name}'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          // Line items
          Text('Line Items', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...invoice.lineItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item.description)),
                  Text('x${item.quantity}'),
                  const SizedBox(width: 16),
                  Text('${item.totalPrice.toStringAsFixed(2)} \u20AC'),
                ],
              ),
            ),
          ),
          const Divider(),
          const SizedBox(height: 8),
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '${invoice.totalAmount.toStringAsFixed(2)} \u20AC',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Action buttons
          if (invoice.status != InvoiceStatus.cancelled) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context
                    .read<InvoiceDetailBloc>()
                    .add(const ExportToPdfEvent()),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Export to PDF'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmVoid(context),
                icon: const Icon(Icons.block),
                label: const Text('Void Invoice'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmVoid(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Void Invoice?'),
        content: const Text(
          'This action cannot be undone. '
          'The invoice will be marked as cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context
                  .read<InvoiceDetailBloc>()
                  .add(const VoidInvoiceDetailEvent());
            },
            child: const Text('Void'),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}
