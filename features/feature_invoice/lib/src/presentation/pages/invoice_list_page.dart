import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_state.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class InvoiceListPage extends StatelessWidget {
  const InvoiceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceListBloc, InvoiceListState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;

            return Scaffold(
              appBar: AppBar(title: const Text('Invoices')),
              body: switch (state) {
                InvoiceListInitial() ||
                InvoiceListLoading() =>
                  const Center(child: CircularProgressIndicator()),
                InvoiceListError(:final failure) => _ErrorView(
                    message: failure.message,
                    onRetry: () => context
                        .read<InvoiceListBloc>()
                        .add(const FetchInvoicesEvent()),
                  ),
                InvoiceListLoaded(:final invoices) when invoices.isEmpty =>
                  const _EmptyView(),
                final InvoiceListLoaded loaded when isWide =>
                  _TabletLayout(state: loaded),
                final InvoiceListLoaded loaded =>
                  _MobileLayout(state: loaded),
              },
            );
          },
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('No invoices yet'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.goNamed('pos'),
            child: const Text('Create Invoice'),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error: $message'),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.state});

  final InvoiceListLoaded state;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: state.invoices.length,
      itemBuilder: (context, index) {
        final invoice = state.invoices[index];
        return _InvoiceCard(
          invoice: invoice,
          onTap: () => context.goNamed(
            'invoice_detail',
            pathParameters: {'id': invoice.id},
          ),
        );
      },
    );
  }
}

class _TabletLayout extends StatelessWidget {
  const _TabletLayout({required this.state});

  final InvoiceListLoaded state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 320,
          child: ListView.builder(
            itemCount: state.invoices.length,
            itemBuilder: (context, index) {
              final invoice = state.invoices[index];
              return _InvoiceListTile(
                invoice: invoice,
                isSelected: state.selectedInvoiceId == invoice.id,
                onTap: () => context
                    .read<InvoiceListBloc>()
                    .add(SelectInvoiceEvent(invoice.id)),
              );
            },
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: state.selectedInvoiceId != null
              ? _InlineDetailPanel(invoiceId: state.selectedInvoiceId!)
              : const Center(child: Text('Select an invoice')),
        ),
      ],
    );
  }
}

class _InlineDetailPanel extends StatelessWidget {
  const _InlineDetailPanel({required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(invoiceId),
      create: (_) => GetIt.instance<InvoiceDetailBloc>()
        ..add(FetchInvoiceEvent(invoiceId)),
      child: BlocBuilder<InvoiceDetailBloc, InvoiceDetailState>(
        builder: (context, state) {
          return switch (state) {
            InvoiceDetailInitial() ||
            InvoiceDetailLoading() =>
              const Center(child: CircularProgressIndicator()),
            InvoiceDetailLoaded(:final invoice) ||
            InvoiceDetailActionInProgress(:final invoice) ||
            InvoiceDetailActionSuccess(:final invoice) =>
              _InvoiceDetailContent(invoice: invoice),
            InvoiceDetailError(:final failure) =>
              Center(child: Text('Error: ${failure.message}')),
          };
        },
      ),
    );
  }
}

class _InvoiceDetailContent extends StatelessWidget {
  const _InvoiceDetailContent({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            invoice.displayNumber,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Date: ${_formatDate(invoice.issuedAt)}'),
          Text('Status: ${invoice.status.name}'),
          const SizedBox(height: 16),
          const Divider(),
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
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final Invoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: invoice.invoiceType == InvoiceType.f1
              ? theme.colorScheme.primary
              : theme.colorScheme.tertiary,
          child: Text(
            invoice.invoiceType == InvoiceType.f1 ? 'F1' : 'F2',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(invoice.displayNumber),
        subtitle: Text(_formatDate(invoice.issuedAt)),
        trailing: Text(
          '€${invoice.totalAmount.toStringAsFixed(2)}',
          style: theme.textTheme.titleMedium,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _InvoiceListTile extends StatelessWidget {
  const _InvoiceListTile({
    required this.invoice,
    required this.isSelected,
    required this.onTap,
  });

  final Invoice invoice;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      selected: isSelected,
      selectedTileColor: theme.colorScheme.primaryContainer,
      leading: CircleAvatar(
        backgroundColor: invoice.invoiceType == InvoiceType.f1
            ? theme.colorScheme.primary
            : theme.colorScheme.tertiary,
        child: Text(
          invoice.invoiceType == InvoiceType.f1 ? 'F1' : 'F2',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(invoice.displayNumber),
      subtitle: Text(_formatDate(invoice.issuedAt)),
      trailing: Text(
        '€${invoice.totalAmount.toStringAsFixed(2)}',
        style: theme.textTheme.bodySmall,
      ),
      onTap: onTap,
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}
