import 'package:feature_invoice/src/presentation/widgets/invoice_detail_content.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Full-screen invoice detail page used on mobile.
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.invoiceDetailsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: InvoiceDetailContent(invoiceId: invoiceId),
    );
  }
}
