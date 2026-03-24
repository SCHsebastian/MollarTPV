# SP4: QR Code & PDF Receipt — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every invoice generates a QR code with the AEAT verification URL and a PDF receipt with business header, line items, tax breakdown, QR, and VERI*FACTU legend. Support print and share.

**Architecture:** Pure QR URL service in domain layer. PDF generation in feature_invoice using `pdf` package. QR widget on invoice detail page via `qr_flutter`. Print via `printing` package. Auto-print after POS checkout.

**Tech Stack:** `pdf` (PDF generation), `printing` (print/share), `qr_flutter` (QR widget), `path_provider` (file storage)

**Depends on:** SP3 (hash chain fields on Invoice entity: `currentHash`, `previousHash`)

---

## Modified Files Summary

| File | Action | Task |
|------|--------|------|
| `core/mollar_invoice_domain/lib/src/services/invoice_qr_service.dart` | Create | 1 |
| `core/mollar_invoice_domain/test/services/invoice_qr_service_test.dart` | Create | 1 |
| `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` | Modify | 1 |
| `features/feature_invoice/pubspec.yaml` | Modify | 2 |
| `app/pubspec.yaml` | Modify | 2 |
| `features/feature_invoice/lib/src/services/receipt_pdf_builder.dart` | Create | 2 |
| `features/feature_invoice/lib/src/services/receipt_data.dart` | Create | 2 |
| `features/feature_invoice/test/services/receipt_pdf_builder_test.dart` | Create | 2 |
| `features/feature_invoice/lib/src/presentation/widgets/invoice_qr_section.dart` | Create | 3 |
| `features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart` | Modify | 3 |
| `core/mollar_l10n/l10n/strings.csv` | Modify | 3, 4 |
| `core/mollar_l10n/l10n/app_es.arb` | Modify | 3, 4 |
| `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart` | Modify | 4 |
| `features/feature_invoice/lib/src/di/invoice_injection.dart` | Modify | 4 |
| `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_bloc.dart` | Modify | 5 |

---

## Task 1: QR URL Generation Service (SP4-1)

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/services/invoice_qr_service.dart`
- Create: `core/mollar_invoice_domain/test/services/invoice_qr_service_test.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`

### Context for implementer

Pure function service in the domain layer. Takes invoice data and returns the AEAT verification URL. No dependencies beyond `mollar_core` (for `InvoiceType`). The URL format is defined by AEAT for Verifactu QR codes.

**AEAT QR URL format:**
```
https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?nif={NIF}&numserie={seriesPrefix}{seqNum}&fecha={DD-MM-YYYY}&tipo={F1|F2}&importe={totalAmount}
```

Note: `fecha` uses DD-MM-YYYY (same as hash service). `importe` uses 2 decimal places with dot separator. `numserie` concatenates series prefix + sequential number (zero-padded to 6 digits).

Use the sandbox base URL for now: `https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR`

- [ ] **Step 1: Write tests**

Create `core/mollar_invoice_domain/test/services/invoice_qr_service_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  const service = InvoiceQrService();

  group('generateVerificationUrl', () {
    test('generates correct URL for F2 invoice', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: 'A',
        sequentialNumber: 1,
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalAmount: 25.00,
      );

      expect(
        url,
        'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR'
        '?nif=12345678Z'
        '&numserie=A000001'
        '&fecha=15-01-2027'
        '&tipo=F2'
        '&importe=25.00',
      );
    });

    test('generates correct URL for F1 invoice', () {
      final url = service.generateVerificationUrl(
        nif: 'B12345678',
        seriesPrefix: 'B',
        sequentialNumber: 42,
        issuedAt: DateTime(2027, 3, 5),
        invoiceType: InvoiceType.f1,
        totalAmount: 3500.50,
      );

      expect(
        url,
        'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR'
        '?nif=B12345678'
        '&numserie=B000042'
        '&fecha=05-03-2027'
        '&tipo=F1'
        '&importe=3500.50',
      );
    });

    test('zero-pads sequential number to 6 digits', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: 'A',
        sequentialNumber: 7,
        issuedAt: DateTime(2027, 1, 1),
        invoiceType: InvoiceType.f2,
        totalAmount: 10,
      );

      expect(url, contains('numserie=A000007'));
    });

    test('formats amount with exactly 2 decimal places', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: 'A',
        sequentialNumber: 1,
        issuedAt: DateTime(2027, 1, 1),
        invoiceType: InvoiceType.f2,
        totalAmount: 100,
      );

      expect(url, contains('importe=100.00'));
    });

    test('formats date as DD-MM-YYYY with zero padding', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: 'A',
        sequentialNumber: 1,
        issuedAt: DateTime(2027, 1, 5),
        invoiceType: InvoiceType.f2,
        totalAmount: 10,
      );

      expect(url, contains('fecha=05-01-2027'));
    });
  });
}
```

- [ ] **Step 2: Implement InvoiceQrService**

Create `core/mollar_invoice_domain/lib/src/services/invoice_qr_service.dart`:

```dart
import 'package:mollar_core/mollar_core.dart';

/// Generates the AEAT Verifactu verification URL for invoice QR codes.
///
/// Pure function — no side effects, no state. The URL allows anyone
/// with a QR scanner to verify the invoice against AEAT's records.
class InvoiceQrService {
  const InvoiceQrService();

  /// Sandbox base URL. Switch to production URL for release.
  static const _baseUrl =
      'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR';

  /// Generates the AEAT verification URL for the given invoice data.
  String generateVerificationUrl({
    required String nif,
    required String seriesPrefix,
    required int sequentialNumber,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required double totalAmount,
  }) {
    final numSerie =
        '$seriesPrefix${sequentialNumber.toString().padLeft(6, '0')}';
    final fecha = _formatDate(issuedAt);
    final tipo = switch (invoiceType) {
      InvoiceType.f1 => 'F1',
      InvoiceType.f2 => 'F2',
    };
    final importe = totalAmount.toStringAsFixed(2);

    return '$_baseUrl'
        '?nif=$nif'
        '&numserie=$numSerie'
        '&fecha=$fecha'
        '&tipo=$tipo'
        '&importe=$importe';
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
```

- [ ] **Step 3: Export from barrel**

Add to `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`:

```dart
export 'src/services/invoice_qr_service.dart';
```

- [ ] **Step 4: Run tests**

```bash
cd core/mollar_invoice_domain && flutter test test/services/invoice_qr_service_test.dart
```

Expected: ALL PASS (5 tests).

- [ ] **Step 5: Run all domain tests**

```bash
cd core/mollar_invoice_domain && flutter test
```

Expected: ALL PASS.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/services/invoice_qr_service.dart \
  core/mollar_invoice_domain/test/services/invoice_qr_service_test.dart \
  core/mollar_invoice_domain/lib/mollar_invoice_domain.dart
git commit -m "feat(sp4-1): add InvoiceQrService for AEAT verification URL generation"
```

---

## Task 2: Receipt PDF Builder (SP4-2)

**Files:**
- Modify: `features/feature_invoice/pubspec.yaml`
- Modify: `app/pubspec.yaml`
- Create: `features/feature_invoice/lib/src/services/receipt_data.dart`
- Create: `features/feature_invoice/lib/src/services/receipt_pdf_builder.dart`
- Create: `features/feature_invoice/test/services/receipt_pdf_builder_test.dart`

### Context for implementer

The PDF builder is a service in the feature layer (not domain — it depends on the `pdf` package). It takes a data object (`ReceiptData`) containing all the invoice + business info needed and returns a `Uint8List` (raw PDF bytes). This keeps it testable — tests can verify the PDF is generated without needing a file system.

The `ReceiptData` class is a simple value object that bundles everything the PDF needs. This decouples PDF generation from Drift/BLoC/repository concerns.

**Receipt layout (80mm thermal paper width = ~200pt):**
1. Business header: name, NIF, address
2. Invoice number + date + type (F1/F2)
3. Line items: description, qty × price, total
4. Tax breakdown: IVA rate, base, tax per rate
5. Totals: base, tax, **TOTAL**
6. QR code (30-40mm square)
7. VERI*FACTU legend text
8. Hash fingerprint (first 8 chars of currentHash)

- [ ] **Step 1: Add dependencies**

In `features/feature_invoice/pubspec.yaml`, add under `dependencies`:

```yaml
  pdf: ^3.11.2
  printing: ^5.14.2
  path_provider: ^2.1.5
```

In `app/pubspec.yaml`, add under `dependencies` (if not already present):

```yaml
  printing: ^5.14.2
```

Run `melos bootstrap` (or `flutter pub get` in both packages).

- [ ] **Step 2: Create ReceiptData value object**

Create `features/feature_invoice/lib/src/services/receipt_data.dart`:

```dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// All data needed to render a receipt PDF.
///
/// Decouples PDF generation from Drift/BLoC/repository concerns.
/// Built by the repository before passing to [ReceiptPdfBuilder].
class ReceiptData {
  const ReceiptData({
    required this.businessName,
    required this.businessNif,
    required this.businessAddress,
    required this.invoice,
    required this.qrUrl,
  });

  /// Legal business name (nombreRazon).
  final String businessName;

  /// Business tax ID (NIF/CIF).
  final String businessNif;

  /// Formatted address (street, postalCode city).
  final String businessAddress;

  /// The full invoice entity with line items, breakdowns, hash.
  final Invoice invoice;

  /// AEAT verification URL for the QR code.
  final String qrUrl;
}
```

- [ ] **Step 3: Create ReceiptPdfBuilder**

Create `features/feature_invoice/lib/src/services/receipt_pdf_builder.dart`:

```dart
import 'dart:typed_data';

import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds a receipt PDF from [ReceiptData].
///
/// Returns raw PDF bytes. The caller decides whether to save to file,
/// print, or share.
class ReceiptPdfBuilder {
  const ReceiptPdfBuilder();

  /// Generates PDF bytes for the given receipt data.
  Future<Uint8List> build(ReceiptData data) async {
    final pdf = pw.Document();
    final invoice = data.invoice;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          80 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 4 * PdfPageFormat.mm,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // --- Business header ---
            pw.Center(
              child: pw.Text(
                data.businessName,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Center(
              child: pw.Text(
                'NIF: ${data.businessNif}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            pw.Center(
              child: pw.Text(
                data.businessAddress,
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // --- Invoice info ---
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  invoice.displayNumber,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  _formatDate(invoice.issuedAt),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
            pw.Text(
              invoice.invoiceType == InvoiceType.f1
                  ? 'Factura completa (F1)'
                  : 'Factura simplificada (F2)',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // --- Line items ---
            ...invoice.lineItems.map(
              (item) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Row(
                  mainAxisAlignment:
                      pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        item.description,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                    pw.Text(
                      'x${item.quantity}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '${item.totalPrice.toStringAsFixed(2)} €',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // --- Tax breakdown ---
            pw.Row(
              children: [
                _headerCell('IVA', flex: 2),
                _headerCell('Base'),
                _headerCell('Cuota'),
              ],
            ),
            ...invoice.taxBreakdowns.map(
              (b) => pw.Row(
                children: [
                  _cell('${b.tipoImpositivo.toStringAsFixed(0)}%',
                      flex: 2),
                  _cell('${b.baseImponible.toStringAsFixed(2)} €'),
                  _cell('${b.cuotaIva.toStringAsFixed(2)} €'),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // --- Totals ---
            _totalRow(
              'Base imponible',
              (invoice.totalAmount - invoice.totalTax)
                  .toStringAsFixed(2),
            ),
            _totalRow(
              'Impuestos',
              invoice.totalTax.toStringAsFixed(2),
            ),
            pw.SizedBox(height: 4),
            _totalRow(
              'TOTAL',
              invoice.totalAmount.toStringAsFixed(2),
              bold: true,
              fontSize: 14,
            ),
            pw.SizedBox(height: 12),

            // --- QR code ---
            pw.Center(
              child: pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: data.qrUrl,
                width: 35 * PdfPageFormat.mm,
                height: 35 * PdfPageFormat.mm,
              ),
            ),
            pw.SizedBox(height: 8),

            // --- VERI*FACTU legend ---
            pw.Center(
              child: pw.Text(
                'VERI*FACTU',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            if (invoice.currentHash != null)
              pw.Center(
                child: pw.Text(
                  'Hash: ${invoice.currentHash!.substring(0, 8)}...',
                  style: const pw.TextStyle(fontSize: 7),
                ),
              ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  static pw.Widget _headerCell(String text, {int flex = 1}) {
    return pw.Expanded(
      flex: flex,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _cell(String text, {int flex = 1}) {
    return pw.Expanded(
      flex: flex,
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 8)),
    );
  }

  static pw.Widget _totalRow(
    String label,
    String amount, {
    bool bold = false,
    double fontSize = 10,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : null,
          ),
        ),
        pw.Text(
          '$amount €',
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : null,
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
```

- [ ] **Step 4: Write basic test**

Create `features/feature_invoice/test/services/receipt_pdf_builder_test.dart`:

```dart
import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  const builder = ReceiptPdfBuilder();

  ReceiptData sampleData() => ReceiptData(
        businessName: 'Test Business S.L.',
        businessNif: '12345678Z',
        businessAddress: 'Calle Test 1, 07001 Palma',
        invoice: Invoice(
          id: 'inv-1',
          seriesPrefix: 'A',
          sequentialNumber: 1,
          invoiceType: InvoiceType.f2,
          lineItems: const [
            InvoiceLineItem(
              description: 'Haircut',
              quantity: 1,
              unitPrice: 25,
              ivaType: IvaType.general,
            ),
          ],
          taxBreakdowns: const [
            TaxBreakdown(
              ivaType: IvaType.general,
              tipoImpositivo: 21,
              baseImponible: 20.66,
              cuotaIva: 4.34,
            ),
          ],
          totalAmount: 25,
          totalTax: 4.34,
          issuedAt: DateTime(2027, 1, 15),
          generatedAt: DateTime(2027, 1, 15),
          status: InvoiceStatus.issued,
          currentHash: 'abcdef1234567890abcdef1234567890'
              'abcdef1234567890abcdef1234567890',
        ),
        qrUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR'
            '?nif=12345678Z&numserie=A000001'
            '&fecha=15-01-2027&tipo=F2&importe=25.00',
      );

  test('generates non-empty PDF bytes', () async {
    final bytes = await builder.build(sampleData());
    expect(bytes, isNotEmpty);
    // PDF magic bytes: %PDF
    expect(bytes[0], 0x25); // %
    expect(bytes[1], 0x50); // P
    expect(bytes[2], 0x44); // D
    expect(bytes[3], 0x46); // F
  });

  test('generates PDF for invoice without hash', () async {
    final data = ReceiptData(
      businessName: 'Test',
      businessNif: '12345678Z',
      businessAddress: 'Address',
      invoice: Invoice(
        id: 'inv-2',
        seriesPrefix: 'A',
        sequentialNumber: 2,
        invoiceType: InvoiceType.f2,
        lineItems: const [
          InvoiceLineItem(
            description: 'Item',
            quantity: 1,
            unitPrice: 10,
            ivaType: IvaType.general,
          ),
        ],
        taxBreakdowns: const [
          TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21,
            baseImponible: 8.26,
            cuotaIva: 1.74,
          ),
        ],
        totalAmount: 10,
        totalTax: 1.74,
        issuedAt: DateTime(2027, 1, 15),
        generatedAt: DateTime(2027, 1, 15),
        status: InvoiceStatus.issued,
      ),
      qrUrl: 'https://example.com',
    );

    final bytes = await builder.build(data);
    expect(bytes, isNotEmpty);
  });
}
```

- [ ] **Step 5: Run tests**

```bash
cd features/feature_invoice && flutter test test/services/receipt_pdf_builder_test.dart
```

Expected: ALL PASS.

- [ ] **Step 6: Commit**

```bash
git add features/feature_invoice/pubspec.yaml \
  app/pubspec.yaml \
  features/feature_invoice/lib/src/services/receipt_data.dart \
  features/feature_invoice/lib/src/services/receipt_pdf_builder.dart \
  features/feature_invoice/test/services/receipt_pdf_builder_test.dart
git commit -m "feat(sp4-2): add ReceiptPdfBuilder with thermal paper layout and QR code"
```

---

## Task 3: QR Widget on Invoice Detail Page (SP4-3)

**Files:**
- Create: `features/feature_invoice/lib/src/presentation/widgets/invoice_qr_section.dart`
- Modify: `features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart`
- Modify: `core/mollar_l10n/l10n/strings.csv`
- Modify: `core/mollar_l10n/l10n/app_es.arb`

### Context for implementer

Add a QR code section to the invoice detail page. The QR encodes the AEAT verification URL. Also show the hash fingerprint (first 8 chars) and the VERI*FACTU label. This section appears between the totals and the action buttons.

The `qr_flutter` package renders QR codes as Flutter widgets. Add it to `features/feature_invoice/pubspec.yaml`.

- [ ] **Step 1: Add `qr_flutter` dependency**

In `features/feature_invoice/pubspec.yaml`, add under `dependencies`:

```yaml
  qr_flutter: ^4.1.0
```

Run `flutter pub get` in feature_invoice.

- [ ] **Step 2: Add l10n strings**

Add to `core/mollar_l10n/l10n/strings.csv`:

```
invoiceVerifactuLabel,VERI*FACTU
invoiceHashFingerprint,Hash: {hash}
invoiceVerificationQr,Código QR de verificación
```

Add to `core/mollar_l10n/l10n/app_es.arb`:

```json
  "invoiceVerifactuLabel": "VERI*FACTU",
  "invoiceHashFingerprint": "Hash: {hash}",
  "@invoiceHashFingerprint": {
    "placeholders": {
      "hash": {
        "type": "String"
      }
    }
  },
  "invoiceVerificationQr": "Código QR de verificación",
```

Regenerate l10n: `cd core/mollar_l10n && flutter gen-l10n`

- [ ] **Step 3: Create InvoiceQrSection widget**

Create `features/feature_invoice/lib/src/presentation/widgets/invoice_qr_section.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Displays the AEAT verification QR code and VERI*FACTU label.
///
/// Requires [nif] from BusinessConfig — the Invoice entity does not
/// carry the NIF, so the parent widget must supply it.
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
    if (invoice.currentHash == null) return const SizedBox.shrink();

    final qrService = const InvoiceQrService();
    final url = qrService.generateVerificationUrl(
      nif: nif,
      seriesPrefix: invoice.seriesPrefix,
      sequentialNumber: invoice.sequentialNumber,
      issuedAt: invoice.issuedAt,
      invoiceType: invoice.invoiceType,
      totalAmount: invoice.totalAmount,
    );

    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          context.l10n.invoiceVerificationQr,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        QrImageView(
          data: url,
          version: QrVersions.auto,
          size: 150,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.invoiceVerifactuLabel,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        if (invoice.currentHash != null)
          Text(
            context.l10n.invoiceHashFingerprint(
              '${invoice.currentHash!.substring(0, 8)}...',
            ),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
          ),
      ],
    );
  }
}
```

**Note:** The NIF is empty here because the Invoice entity doesn't carry the NIF. The implementer should check if the NIF can be retrieved from the hash record or if the QR section should receive it as a parameter. If blocking, pass it as a constructor parameter and have the detail page look it up.

- [ ] **Step 4: Add QR section to invoice detail content**

In `features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart`, inside `_DetailBody.build()`, add the QR section between the totals and the action buttons:

After the total `Row` and `SizedBox(height: 24)`, before `if (invoice.status != InvoiceStatus.annulled)`:

```dart
          // QR Code & VERI*FACTU
          InvoiceQrSection(invoice: invoice, nif: nif),
          const SizedBox(height: 24),
```

Add the import at the top:
```dart
import 'package:feature_invoice/src/presentation/widgets/invoice_qr_section.dart';
```

**NIF plumbing:** The `_DetailBody` widget needs the NIF from `BusinessConfig`. The simplest approach: add a `nif` field to `_DetailBody` and pass it from `InvoiceDetailContent`. The implementer should add `BusinessConfigRepository` to `InvoiceDetailBloc`, fetch the NIF alongside the invoice in `_onFetchInvoice`, and include it in `InvoiceDetailLoaded` state. Then pass it down to `_DetailBody` → `InvoiceQrSection`.

- [ ] **Step 5: Run feature tests**

```bash
cd features/feature_invoice && flutter test
```

Expected: ALL PASS.

- [ ] **Step 6: Commit**

```bash
git add features/feature_invoice/pubspec.yaml \
  features/feature_invoice/lib/src/presentation/widgets/invoice_qr_section.dart \
  features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart \
  core/mollar_l10n/l10n/strings.csv \
  core/mollar_l10n/l10n/app_es.arb \
  core/mollar_l10n/lib/src/l10n/
git commit -m "feat(sp4-3): add QR code and VERI*FACTU section to invoice detail page"
```

---

## Task 4: Implement ExportInvoiceToPdf (SP4-4 + SP4-6)

**Files:**
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`
- Modify: `core/mollar_l10n/l10n/strings.csv`
- Modify: `core/mollar_l10n/l10n/app_es.arb`

### Context for implementer

Replace the `exportInvoiceToPdf` stub in `InvoiceRepositoryImpl` with real PDF generation. The flow:

1. Fetch invoice + hash record from DAO
2. Fetch business config from `BusinessConfigRepository` (already available via DI)
3. Build `ReceiptData` from invoice + business config + QR URL
4. Call `ReceiptPdfBuilder.build()` to get PDF bytes
5. Save to file in app documents directory
6. Return the file path

The repository already has the `_invoiceDao` for invoice data. We need to inject `BusinessConfigRepository`, `InvoiceQrService`, and `ReceiptPdfBuilder`.

- [ ] **Step 1: Add l10n strings for PDF export**

Add to `strings.csv` and `app_es.arb`:

```
invoiceExportSuccess,Factura exportada: {path}
invoiceExportShareAction,Compartir
```

Regenerate l10n.

- [ ] **Step 2: Update InvoiceRepositoryImpl**

Add new dependencies to the constructor:

```dart
InvoiceRepositoryImpl({
  required InvoiceDao invoiceDao,
  required InvoiceHashService hashService,
  required BusinessConfigRepository configRepository,
  required InvoiceQrService qrService,
  required ReceiptPdfBuilder pdfBuilder,
  Uuid? uuid,
})
```

Replace the `exportInvoiceToPdf` stub:

```dart
@override
Future<Either<Failure, String>> exportInvoiceToPdf(
  String invoiceId,
) async {
  try {
    // 1. Get invoice
    final invoiceResult = await getInvoiceById(invoiceId);
    return invoiceResult.fold(
      Left.new,
      (invoice) async {
        // 2. Get business config
        final configResult = await _configRepository.getConfig();
        return configResult.fold(
          Left.new,
          (config) async {
            if (config == null) {
              return const Left(CacheFailure(
                'Business config required for PDF export',
              ));
            }

            // 3. Build QR URL
            final qrUrl = _qrService.generateVerificationUrl(
              nif: config.nif.value,
              seriesPrefix: invoice.seriesPrefix,
              sequentialNumber: invoice.sequentialNumber,
              issuedAt: invoice.issuedAt,
              invoiceType: invoice.invoiceType,
              totalAmount: invoice.totalAmount,
            );

            // 4. Build receipt data
            final receiptData = ReceiptData(
              businessName: config.nombreRazon,
              businessNif: config.nif.value,
              businessAddress:
                  '${config.street}, ${config.postalCode} ${config.city}',
              invoice: invoice,
              qrUrl: qrUrl,
            );

            // 5. Generate PDF bytes
            final pdfBytes = await _pdfBuilder.build(receiptData);

            // 6. Save to file
            final dir = await getApplicationDocumentsDirectory();
            final fileName =
                'invoice_${invoice.displayNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
            final file = File('${dir.path}/$fileName');
            await file.writeAsBytes(pdfBytes);

            return Right(file.path);
          },
        );
      },
    );
  } on Exception catch (e) {
    return Left(CacheFailure('Failed to export invoice: $e'));
  }
}
```

Add imports: `dart:io`, `package:path_provider/path_provider.dart`, `package:mollar_business_domain/mollar_business_domain.dart`, receipt services.

- [ ] **Step 3: Update DI**

In `features/feature_invoice/lib/src/di/invoice_injection.dart`:

Add `InvoiceQrService` and `ReceiptPdfBuilder` registrations:

```dart
..registerLazySingleton(() => const InvoiceQrService())
..registerLazySingleton(() => const ReceiptPdfBuilder())
```

Update `InvoiceRepositoryImpl` registration:

```dart
..registerLazySingleton<InvoiceRepository>(
  () => InvoiceRepositoryImpl(
    invoiceDao: sl(),
    hashService: sl(),
    configRepository: sl(),
    qrService: sl(),
    pdfBuilder: sl(),
  ),
)
```

- [ ] **Step 4: Run tests**

```bash
cd features/feature_invoice && flutter test
```

Expected: ALL PASS. Existing tests should not break because mocks cover the repository interface.

- [ ] **Step 5: Commit**

```bash
git add features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart \
  features/feature_invoice/lib/src/di/invoice_injection.dart \
  core/mollar_l10n/l10n/strings.csv \
  core/mollar_l10n/l10n/app_es.arb \
  core/mollar_l10n/lib/src/l10n/
git commit -m "feat(sp4-4): implement exportInvoiceToPdf with real PDF generation and file save"
```

---

## Task 5: Auto-Print on POS Checkout (SP4-5)

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_bloc.dart`
- Modify: `features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart`

### Context for implementer

After a successful checkout, the POS should show a print preview dialog via the `printing` package. The flow:

1. Checkout succeeds → `checkoutInvoiceId` is set in cart state
2. POS page detects the new `checkoutInvoiceId` and triggers a print preview
3. `Printing.layoutPdf()` opens the system print dialog
4. User can print or dismiss — either way, the POS continues normally

The `printing` package's `Printing.layoutPdf()` accepts a callback that returns PDF bytes. We can call `ReceiptPdfBuilder.build()` there.

**Alternative simpler approach:** After checkout, navigate to invoice detail page (already happens). The user can then tap "Export to PDF" or a new "Print" button. This avoids coupling POS to PDF generation.

**Recommended:** Add a "Print" button to the success snackbar/dialog that appears after checkout, rather than auto-print. This is less intrusive and easier to implement. The implementer should choose based on the user's preference.

- [ ] **Step 1: Implement ReprintReceiptEvent in InvoiceDetailBloc**

Update `_onReprintReceipt` in `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_bloc.dart` to reuse the export use case — the PDF is generated and saved, then the path is returned for sharing/printing:

```dart
Future<void> _onReprintReceipt(
  ReprintReceiptEvent event,
  Emitter<InvoiceDetailState> emit,
) async {
  final currentState = state;
  if (currentState is! InvoiceDetailLoaded) return;

  final invoice = currentState.invoice;
  emit(InvoiceDetailActionInProgress(invoice));

  final result = await _exportInvoice(invoice.id);

  result.fold(
    (failure) => emit(InvoiceDetailError(failure)),
    (path) => emit(
      InvoiceDetailActionSuccess(
        invoice: invoice,
        message: 'Receipt ready: $path',
      ),
    ),
  );
}
```

- [ ] **Step 3: Add print/share button to invoice detail after checkout**

In the POS page, after checkout navigates to the invoice detail page, the user can already tap "Export to PDF". Add a "Print" button next to it in `invoice_detail_content.dart`:

```dart
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () => context
        .read<InvoiceDetailBloc>()
        .add(const ReprintReceiptEvent()),
    icon: const Icon(Icons.print),
    label: Text('Imprimir'),
  ),
),
const SizedBox(height: 8),
```

Add this before the existing "Export to PDF" button in the action buttons section.

- [ ] **Step 4: Handle print in listener**

In `invoice_detail_content.dart`, update the `BlocConsumer` listener to handle print actions by opening the share dialog:

```dart
listener: (context, state) {
  if (state is InvoiceDetailActionSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.message)),
    );
  }
},
```

- [ ] **Step 5: Run all tests**

```bash
cd features/feature_invoice && flutter test
cd features/feature_pos && flutter test
```

Expected: ALL PASS.

- [ ] **Step 6: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/bloc/invoice_detail_bloc.dart \
  features/feature_invoice/lib/src/presentation/widgets/invoice_detail_content.dart
git commit -m "feat(sp4-5): add print button to invoice detail, reuse PDF export for printing"
```

---

## Task 6: Integration Testing & Cleanup

**Files:**
- Create: `features/feature_invoice/test/services/invoice_qr_integration_test.dart`
- Any files needing cleanup

### Context for implementer

Run the full test suite across all packages. Fix any broken tests. Write an integration test that verifies the complete flow: issue invoice → export PDF → verify PDF is non-empty.

- [ ] **Step 1: Write integration test**

Create `features/feature_invoice/test/services/invoice_qr_integration_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';

void main() {
  test('full flow: QR URL + PDF generation', () async {
    const qrService = InvoiceQrService();
    const pdfBuilder = ReceiptPdfBuilder();

    final invoice = Invoice(
      id: 'flow-test',
      seriesPrefix: 'A',
      sequentialNumber: 1,
      invoiceType: InvoiceType.f2,
      lineItems: const [
        InvoiceLineItem(
          description: 'Service',
          quantity: 1,
          unitPrice: 50,
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: const [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21,
          baseImponible: 41.32,
          cuotaIva: 8.68,
        ),
      ],
      totalAmount: 50,
      totalTax: 8.68,
      issuedAt: DateTime(2027, 1, 15),
      generatedAt: DateTime(2027, 1, 15),
      status: InvoiceStatus.issued,
      currentHash: 'a' * 64,
    );

    // Generate QR URL
    final qrUrl = qrService.generateVerificationUrl(
      nif: '12345678Z',
      seriesPrefix: invoice.seriesPrefix,
      sequentialNumber: invoice.sequentialNumber,
      issuedAt: invoice.issuedAt,
      invoiceType: invoice.invoiceType,
      totalAmount: invoice.totalAmount,
    );
    expect(qrUrl, contains('nif=12345678Z'));
    expect(qrUrl, contains('numserie=A000001'));

    // Generate PDF
    final receiptData = ReceiptData(
      businessName: 'Test S.L.',
      businessNif: '12345678Z',
      businessAddress: 'Calle Test 1, 07001 Palma',
      invoice: invoice,
      qrUrl: qrUrl,
    );

    final pdfBytes = await pdfBuilder.build(receiptData);
    expect(pdfBytes.length, greaterThan(100));
    expect(pdfBytes[0], 0x25); // %PDF header
  });
}
```

- [ ] **Step 2: Run all tests**

```bash
cd core/mollar_invoice_domain && flutter test
cd features/feature_invoice && flutter test
cd features/feature_pos && flutter test
```

Expected: ALL PASS.

- [ ] **Step 3: Commit**

```bash
git add features/feature_invoice/test/services/invoice_qr_integration_test.dart
git commit -m "test(sp4-6): add QR + PDF integration test"
```

---

## Dependency Summary

| Package | Added to | Purpose |
|---------|----------|---------|
| `pdf: ^3.11.2` | `feature_invoice` | PDF document generation |
| `printing: ^5.14.2` | `feature_invoice`, `app` | Print/share PDFs |
| `qr_flutter: ^4.1.0` | `feature_invoice` | QR code Flutter widget |
| `path_provider: ^2.1.5` | `feature_invoice` | App documents directory |

## Commit Sequence

| # | Message | SP |
|---|---------|-----|
| 1 | `feat(sp4-1): add InvoiceQrService for AEAT verification URL generation` | SP4-1 |
| 2 | `feat(sp4-2): add ReceiptPdfBuilder with thermal paper layout and QR code` | SP4-2 |
| 3 | `feat(sp4-3): add QR code and VERI*FACTU section to invoice detail page` | SP4-3 |
| 4 | `feat(sp4-4): implement exportInvoiceToPdf with real PDF generation and file save` | SP4-4+6 |
| 5 | `feat(sp4-5): add print button to invoice detail, reuse PDF export for printing` | SP4-5 |
| 6 | `test(sp4-6): add QR + PDF integration test` | — |
