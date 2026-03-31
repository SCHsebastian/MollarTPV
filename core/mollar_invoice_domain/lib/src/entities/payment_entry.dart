import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'payment_entry.freezed.dart';

/// Pago aplicado a una factura.
///
/// A single payment applied to an invoice.
/// An invoice may have multiple [PaymentEntry] records when the customer
/// splits payment across different methods (e.g. part cash, part card).
@freezed
abstract class PaymentEntry with _$PaymentEntry {
  const factory PaymentEntry({
    required PaymentMethod method,
    required Money amount,
  }) = _PaymentEntry;
}
