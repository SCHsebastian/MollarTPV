import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_state.dart';
import 'package:feature_invoice/src/presentation/widgets/invoice_detail_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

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
              appBar: AppBar(title: Text(context.l10n.invoicesTitle)),
              body: () {
                if (state.status == InvoiceListStatus.initial ||
                    state.status == InvoiceListStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == InvoiceListStatus.failure) {
                  return _ErrorView(
                    message: state.error?.message ?? '',
                    onRetry: () => context.read<InvoiceListBloc>().add(
                      const FetchInvoicesEvent(),
                    ),
                  );
                }
                if (state.invoices.isEmpty) {
                  return const _EmptyView();
                }
                if (isWide) {
                  return _TabletLayout(state: state);
                }
                return _MobileLayout(state: state);
              }(),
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
          Text(context.l10n.invoicesEmpty),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.goNamed('pos'),
            child: Text(context.l10n.invoiceCreate),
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
          Text(context.l10n.errorWithMessage(message)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.state});

  final InvoiceListState state;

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

  final InvoiceListState state;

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
                onTap: () => context.read<InvoiceListBloc>().add(
                  SelectInvoiceEvent(invoice.id),
                ),
              );
            },
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: state.selectedInvoiceId != null
              ? _InlineDetailPanel(invoiceId: state.selectedInvoiceId!)
              : Center(child: Text(context.l10n.invoiceSelectPrompt)),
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
      create: (_) =>
          GetIt.instance<InvoiceDetailBloc>()
            ..add(FetchInvoiceEvent(invoiceId)),
      child: InvoiceDetailContent(invoiceId: invoiceId),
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
            invoice.invoiceType == InvoiceType.f1
                ? context.l10n.invoiceTypeF1
                : context.l10n.invoiceTypeF2,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(invoice.displayNumber),
        subtitle: Text(_formatDate(invoice.issuedAt)),
        trailing: Text(
          '\u20AC${invoice.totalAmount.toFixedString()}',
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
        '\u20AC${invoice.totalAmount.toFixedString()}',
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
