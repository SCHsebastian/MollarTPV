import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Displays the AEAT verification QR code and VERI*FACTU label.
///
/// Renders nothing if the invoice does not yet have a hash (i.e. was issued
/// before the hash chain was introduced) or if the business NIF is not yet
/// configured.
class InvoiceQrSection extends StatelessWidget {
  const InvoiceQrSection({
    required this.invoice,
    required this.nif,
    super.key,
  });

  final Invoice invoice;
  final String nif;

  @override
  Widget build(BuildContext context) {
    if (invoice.currentHash == null || nif.isEmpty) {
      return const SizedBox.shrink();
    }

    final qrService = GetIt.instance<InvoiceQrService>();
    final url = qrService.generateVerificationUrl(
      nif: nif,
      seriesPrefix: invoice.seriesPrefix,
      sequentialNumber: invoice.sequentialNumber,
      issuedAt: invoice.issuedAt,
      invoiceType: invoice.invoiceType,
      totalAmount: invoice.totalAmount,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qrColor = isDark ? Colors.white : Colors.black;

    return Center(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            context.l10n.invoiceVerificationQr,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          QrImageView(
            data: url,
            size: 150,
            eyeStyle: QrEyeStyle(color: qrColor),
            dataModuleStyle: QrDataModuleStyle(color: qrColor),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.invoiceVerifactuLabel,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(
            context.l10n.invoiceHashFingerprint(
              '${invoice.currentHash!.value.substring(0, 8)}...',
            ),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
          ),
        ],
      ),
    );
  }
}
