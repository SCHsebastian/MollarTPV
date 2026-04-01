import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';
import 'package:mollar_invoice_domain/src/entities/tax_breakdown.dart';
import 'package:mollar_invoice_domain/src/value_objects/invoice_hash.dart';

part 'invoice.freezed.dart';

/// Represents the status lifecycle of an invoice.
///
/// - [issued]: Created at checkout.
/// - [paid]: Payment confirmed.
/// - [annulled]: Cancelled via Registro de Anulación (SP5).
/// - [corrected]: Superseded by a Rectificativa (SP5).
enum InvoiceStatus { issued, paid, annulled, corrected }

/// Línea de factura — a single product entry within an invoice.
@freezed
abstract class InvoiceLineItem with _$InvoiceLineItem {
  const factory InvoiceLineItem({
    required String description,
    required int quantity,
    required Money unitPrice,
    required IvaType ivaType,
    String? productId,
    /// Index of the parent line item. Null for normal items.
    /// Non-null for complement sub-lines (points to parent's index in the list).
    int? parentLineIndex,
  }) = _InvoiceLineItem;

  const InvoiceLineItem._();

  /// Computed total — quantity times unit price.
  Money get totalPrice =>
      Money.fromTrusted(quantity * unitPrice.value);
}

/// Factura — aggregate root del contexto de facturación.
///
/// Domain entity representing an invoice in the POS system.
/// This is a pure domain object with no framework dependencies.
/// All monetary values are canonical — computed at issuance and stored.
@freezed
abstract class Invoice with _$Invoice {
  @Assert(
    '(invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5) '
    '? (rectifiedInvoiceId != null && correctionMethod != null) '
    ': (rectifiedInvoiceId == null && correctionMethod == null)',
    'R-type invoices require rectifiedInvoiceId and correctionMethod; '
    'F-types must not have them',
  )
  const factory Invoice({
    required String id,
    required InvoiceSeries seriesPrefix,
    required int sequentialNumber,
    required InvoiceType invoiceType,
    required List<InvoiceLineItem> lineItems,
    required List<TaxBreakdown> taxBreakdowns,
    required Money totalAmount,
    required Money totalTax,
    required DateTime issuedAt,
    required DateTime generatedAt,
    required InvoiceStatus status,
    @Default([]) List<PaymentEntry> payments,
    String? clientId,
    InvoiceHash? currentHash,
    InvoiceHash? previousHash,
    String? rectifiedInvoiceId,
    CorrectionMethod? correctionMethod,
  }) = _Invoice;

  const Invoice._();

  // ── Aggregate Behavior ──────────────────────────────────────────────

  /// Computed total from line items — validation getter.
  /// Does NOT replace stored [totalAmount] (needed for deterministic hash).
  Money get computedTotal => lineItems.fold(
        Money.zero,
        (sum, item) => sum + item.totalPrice,
      );

  /// Sum of all payment amounts applied to this invoice.
  Money get totalPaid => payments.fold(
        Money.zero,
        (sum, p) => sum + p.amount,
      );

  /// Whether all payments cover the total amount.
  bool get isFullyPaid => totalPaid >= totalAmount;

  /// How much is still owed.
  Money get remainingBalance => totalAmount - totalPaid;

  /// Whether this is a corrective invoice (R1 or R5).
  bool get isRectificativa =>
      invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5;

  /// Whether this is a simplified invoice (F2 or R5).
  bool get isSimplified =>
      invoiceType == InvoiceType.f2 || invoiceType == InvoiceType.r5;

  /// Whether this invoice can be voided (anulación).
  bool get canBeVoided => status == InvoiceStatus.paid;

  /// Whether this invoice can be corrected (rectificativa).
  bool get canBeRectified => status == InvoiceStatus.paid;

  /// The rectificativa type that would be issued to correct this invoice.
  /// F2/R5 (simplified) → R5; F1/R1 (full) → R1.
  InvoiceType get rectificativaType =>
      isSimplified ? InvoiceType.r5 : InvoiceType.r1;

  // ── Display ─────────────────────────────────────────────────────────

  /// Display number: e.g., "AF2-000001".
  String get displayNumber {
    final type = switch (invoiceType) {
      InvoiceType.f1 => 'F1',
      InvoiceType.f2 => 'F2',
      InvoiceType.f3 => 'F3',
      InvoiceType.r1 => 'R1',
      InvoiceType.r5 => 'R5',
    };
    final num = sequentialNumber.toString().padLeft(6, '0');
    return '${seriesPrefix.value}$type-$num';
  }
}
