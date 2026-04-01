import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/value_objects/invoice_hash.dart';

/// Huella SHA-256 de la cadena Veri*factu.
///
/// Pure SHA-256 hash computation for Verifactu invoice records.
///
/// Implements the hash formulas from Orden HAC/1177/2024, Annex I:
/// - **Registro de Alta:** Hash for newly issued invoices.
/// - **Registro de Anulación:** Hash for annulled invoices.
///
/// No side effects, no state — deterministic and unit-testable.
class InvoiceHashService {
  const InvoiceHashService();

  /// Computes the SHA-256 hash for a Registro de Facturación de Alta.
  ///
  /// **Monetary precision note:** [totalTax] and [totalAmount] must be the
  /// canonical [Money] values stored in the database (not recomputed from line
  /// items). [Money.toFixedString()] produces deterministic 2-decimal output.
  /// The hash service does not perform rounding — callers must ensure values
  /// are already correctly rounded.
  ///
  /// [previousHash] stays as [String] because the first invoice in a chain
  /// uses an empty string `''`, which is not a valid [InvoiceHash].
  InvoiceHash computeAltaHash({
    required String nif,
    required InvoiceSeries seriesPrefix,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required Money totalTax,
    required Money totalAmount,
    required String previousHash,
    required String generatedAt,
  }) {
    final input = buildAltaInput(
      nif: nif,
      seriesPrefix: seriesPrefix,
      issuedAt: issuedAt,
      invoiceType: invoiceType,
      totalTax: totalTax,
      totalAmount: totalAmount,
      previousHash: previousHash,
      generatedAt: generatedAt,
    );
    return InvoiceHash.fromTrusted(_sha256(input));
  }

  /// Computes the SHA-256 hash for a Registro de Facturación de Anulación.
  ///
  /// [previousHash] stays as [String] — see [computeAltaHash] for rationale.
  InvoiceHash computeAnulacionHash({
    required String nif,
    required InvoiceSeries seriesPrefix,
    required DateTime issuedAt,
    required String previousHash,
    required String generatedAt,
  }) {
    final input = buildAnulacionInput(
      nif: nif,
      seriesPrefix: seriesPrefix,
      issuedAt: issuedAt,
      previousHash: previousHash,
      generatedAt: generatedAt,
    );
    return InvoiceHash.fromTrusted(_sha256(input));
  }

  /// Builds the input string for a Registro de Alta hash.
  /// Visible for testing.
  static String buildAltaInput({
    required String nif,
    required InvoiceSeries seriesPrefix,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required Money totalTax,
    required Money totalAmount,
    required String previousHash,
    required String generatedAt,
  }) {
    final date = _formatDate(issuedAt);
    final type = switch (invoiceType) {
      InvoiceType.f1 => 'F1',
      InvoiceType.f2 => 'F2',
      InvoiceType.f3 => 'F3',
      InvoiceType.r1 => 'R1',
      InvoiceType.r5 => 'R5',
    };
    final tax = totalTax.toFixedString();
    final amount = totalAmount.toFixedString();

    return 'IDEmisorFactura=$nif'
        '&NumSerieFactura=${seriesPrefix.value}'
        '&FechaExpedicionFactura=$date'
        '&TipoFactura=$type'
        '&CuotaTotal=$tax'
        '&ImporteTotal=$amount'
        '&Huella=$previousHash'
        '&FechaHoraHusoGenRegistro=$generatedAt';
  }

  /// Builds the input string for a Registro de Anulación hash.
  static String buildAnulacionInput({
    required String nif,
    required InvoiceSeries seriesPrefix,
    required DateTime issuedAt,
    required String previousHash,
    required String generatedAt,
  }) {
    final date = _formatDate(issuedAt);

    return 'IDEmisorFacturaAnulada=$nif'
        '&NumSerieFacturaAnulada=${seriesPrefix.value}'
        '&FechaExpedicionFacturaAnulada=$date'
        '&Huella=$previousHash'
        '&FechaHoraHusoGenRegistro=$generatedAt';
  }

  /// Formats a [DateTime] as DD-MM-YYYY (zero-padded).
  ///
  /// The caller must ensure [date] is in local time (Spain timezone).
  /// Drift stores DateTime as UTC — convert with `.toLocal()` before passing.
  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day-$month-$year';
  }

  static String _sha256(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
