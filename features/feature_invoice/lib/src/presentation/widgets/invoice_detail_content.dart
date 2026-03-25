import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_state.dart';
import 'package:feature_invoice/src/presentation/widgets/invoice_qr_section.dart';
import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:printing/printing.dart';

/// Reusable invoice detail content used by both the mobile detail page
/// and the tablet inline panel.
///
/// Expects an [InvoiceDetailBloc] in the widget tree (via BlocProvider).
class InvoiceDetailContent extends StatelessWidget {
  const InvoiceDetailContent({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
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
          InvoiceDetailLoaded(:final invoice, :final nif) ||
          InvoiceDetailActionSuccess(:final invoice, :final nif) =>
            _DetailBody(invoice: invoice, nif: nif),
          InvoiceDetailActionInProgress(:final invoice, :final nif) => Stack(
              children: [
                _DetailBody(invoice: invoice, nif: nif),
                const Center(child: CircularProgressIndicator()),
              ],
            ),
          InvoiceDetailError(:final failure) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.l10n.errorWithMessage(failure.message)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context
                        .read<InvoiceDetailBloc>()
                        .add(FetchInvoiceEvent(invoiceId)),
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
        };
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.invoice, required this.nif});

  final Invoice invoice;
  final String nif;

  Color _statusColor(BuildContext context, InvoiceStatus status) {
    final colors = Theme.of(context).colorScheme;
    return switch (status) {
      InvoiceStatus.issued => colors.primary,
      InvoiceStatus.paid => Colors.green,
      InvoiceStatus.annulled => colors.error,
      InvoiceStatus.corrected => colors.tertiary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = invoice.status == InvoiceStatus.annulled
        ? const TextStyle(decoration: TextDecoration.lineThrough)
        : null;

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
                  switch (invoice.invoiceType) {
                    InvoiceType.f1 => context.l10n.invoiceTypeF1Full,
                    InvoiceType.f2 => context.l10n.invoiceTypeF2Full,
                    InvoiceType.r1 => context.l10n.invoiceTypeR1Full,
                    InvoiceType.r5 => context.l10n.invoiceTypeR5Full,
                  },
                ),
              ),
              const Spacer(),
              Chip(
                label: Text(
                  invoice.status.name.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor(context, invoice.status),
                  ),
                ),
                backgroundColor: _statusColor(context, invoice.status)
                    .withValues(alpha: 0.15),
                side: BorderSide(
                  color: _statusColor(context, invoice.status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            invoice.displayNumber,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(context.l10n.invoiceDate(_formatDate(invoice.issuedAt))),
          const SizedBox(height: 8),

          // Annulled / corrected banners
          if (invoice.status == InvoiceStatus.annulled) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.block,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.invoiceVoided,
                      style: TextStyle(
                        color:
                            Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          if (invoice.status == InvoiceStatus.corrected) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note,
                    color: Theme.of(context)
                        .colorScheme
                        .onTertiaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.invoiceCorrected,
                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),

          // Line items
          Text(
            context.l10n.invoiceLineItems,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...invoice.lineItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item.description, style: textStyle)),
                  Text('x${item.quantity}', style: textStyle),
                  const SizedBox(width: 16),
                  Text(
                    '${item.totalPrice.toStringAsFixed(2)} \u20AC',
                    style: textStyle,
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          const SizedBox(height: 8),

          // Tax breakdown table
          Text(
            context.l10n.invoiceTaxBreakdown,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Table(
            children: [
              TableRow(
                children: [
                  Text(
                    context.l10n.invoiceTaxHeaderIva,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.l10n.invoiceTaxHeaderBase,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.l10n.invoiceTaxHeaderTax,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.l10n.invoiceTaxHeaderRate,
                    style: const TextStyle(fontWeight: FontWeight.bold),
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
              Text(
                context.l10n.invoiceBase,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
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
              Text(
                context.l10n.invoiceTax,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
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
              Text(
                context.l10n.invoiceTotal,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '\u20AC${invoice.totalAmount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),

          // Payment info
          if (invoice.payments.isNotEmpty) ...[
            const Divider(),
            const SizedBox(height: 8),
            Text(
              context.l10n.invoicePayment,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...invoice.payments.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          p.method == PaymentMethod.cash
                              ? Icons.payments
                              : Icons.credit_card,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          p.method == PaymentMethod.cash
                              ? context.l10n.paymentCash
                              : context.l10n.paymentCard,
                        ),
                      ],
                    ),
                    Text('${p.amount.toStringAsFixed(2)} \u20AC'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // QR verification section
          InvoiceQrSection(invoice: invoice, nif: nif),
          const SizedBox(height: 24),

          // Action buttons — paid: all actions; annulled/corrected: print/pdf only
          if (invoice.status == InvoiceStatus.paid) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _printInvoice(context),
                icon: const Icon(Icons.print),
                label: Text(context.l10n.invoicePrint),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context
                    .read<InvoiceDetailBloc>()
                    .add(const ExportToPdfEvent()),
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(context.l10n.invoiceExportPdf),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmVoid(context),
                icon: const Icon(Icons.block),
                label: Text(context.l10n.invoiceVoid),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  GoRouter.of(context).push(
                    '/history/${invoice.id}/rectificativa',
                  );
                },
                icon: const Icon(Icons.edit_note),
                label: Text(context.l10n.invoiceRectify),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.tertiary,
                ),
              ),
            ),
          ],

          if (invoice.status == InvoiceStatus.annulled ||
              invoice.status == InvoiceStatus.corrected) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _printInvoice(context),
                icon: const Icon(Icons.print),
                label: Text(context.l10n.invoicePrint),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context
                    .read<InvoiceDetailBloc>()
                    .add(const ExportToPdfEvent()),
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(context.l10n.invoiceExportPdf),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _printInvoice(BuildContext context) async {
    final configRepo = GetIt.instance<BusinessConfigRepository>();
    final configResult = await configRepo.getConfig();
    final config = configResult.getOrElse((_) => null);
    if (config == null) return;

    final qrService = GetIt.instance<InvoiceQrService>();
    final qrUrl = qrService.generateVerificationUrl(
      nif: config.nif.value,
      seriesPrefix: invoice.seriesPrefix,
      sequentialNumber: invoice.sequentialNumber,
      issuedAt: invoice.issuedAt,
      invoiceType: invoice.invoiceType,
      totalAmount: invoice.totalAmount,
    );

    final receiptData = ReceiptData(
      businessName: config.nombreRazon,
      businessNif: config.nif.value,
      businessAddress:
          '${config.street}, ${config.postalCode} ${config.city}',
      invoice: invoice,
      qrUrl: qrUrl,
    );

    const pdfBuilder = ReceiptPdfBuilder();
    final bytes = await pdfBuilder.build(receiptData);

    await Printing.sharePdf(
      bytes: bytes,
      filename: '${invoice.displayNumber}.pdf',
    );
  }

  Future<void> _confirmVoid(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.invoiceVoidConfirmTitle),
        content: Text(
          context.l10n.invoiceVoidConfirmBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context
                  .read<InvoiceDetailBloc>()
                  .add(const VoidInvoiceDetailEvent());
            },
            child: Text(context.l10n.invoiceVoidAction),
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
