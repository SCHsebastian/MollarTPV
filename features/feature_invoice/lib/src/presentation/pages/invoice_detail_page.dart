import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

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
          // Header: type badge + status chip
          Row(
            children: [
              Chip(
                label: Text(
                  invoice.invoiceType == InvoiceType.f1
                      ? 'F1 \u2014 Completa'
                      : 'F2 \u2014 Simplificada',
                ),
              ),
              const Spacer(),
              Chip(label: Text(invoice.status.name.toUpperCase())),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            invoice.displayNumber,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text('Date: ${_formatDate(invoice.issuedAt)}'),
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
          // Tax breakdown table
          Text(
            'Tax Breakdown',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Table(
            children: [
              const TableRow(
                children: [
                  Text(
                    'IVA',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Base',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Tax',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Rate',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              ...invoice.taxBreakdowns.map(
                (b) => TableRow(
                  children: [
                    Text(b.ivaType.name),
                    Text('\u20AC${b.baseImponible.toStringAsFixed(2)}'),
                    Text('\u20AC${b.cuotaIva.toStringAsFixed(2)}'),
                    Text('${b.tipoImpositivo.toStringAsFixed(0)}%'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          // Totals
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Base:', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                '\u20AC${_fmt(invoice.totalAmount - invoice.totalTax)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tax:', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                '\u20AC${invoice.totalTax.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '\u20AC${invoice.totalAmount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Action buttons
          if (invoice.status != InvoiceStatus.annulled) ...[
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

String _fmt(double value) => value.toStringAsFixed(2);

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}
