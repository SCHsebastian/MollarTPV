import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

part 'invoice.freezed.dart';

/// Represents the status lifecycle of an invoice.
enum InvoiceStatus { draft, issued, paid, cancelled }

/// Domain entity representing a single line item within an invoice.
@freezed
abstract class InvoiceLineItem with _$InvoiceLineItem {
  const factory InvoiceLineItem({
    required String description,
    required int quantity,
    required double unitPrice,
    required IvaType ivaType,
    String? productId,
  }) = _InvoiceLineItem;

  const InvoiceLineItem._();

  /// Computed total — quantity times unit price.
  double get totalPrice => quantity * unitPrice;
}

/// Domain entity representing an invoice in the POS system.
///
/// This is a pure domain object with no framework dependencies.
/// Business rules (e.g., total calculation) live here.
@freezed
abstract class Invoice with _$Invoice {
  const factory Invoice({
    required String id,
    required List<InvoiceLineItem> lineItems,
    required DateTime issuedAt,
    required InvoiceStatus status,
  }) = _Invoice;

  const Invoice._();

  /// Computed total — sum of all line item totals.
  double get totalAmount => lineItems.fold<double>(
        0,
        (sum, item) => sum + item.totalPrice,
      );
}
