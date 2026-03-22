import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_event.freezed.dart';

/// Events that the UI can dispatch to the invoice BLoC.
@freezed
sealed class InvoiceEvent with _$InvoiceEvent {
  /// Triggered when the user presses the "Issue Invoice" button.
  const factory InvoiceEvent.issuePressed({
    required List<InvoiceLineItem> lineItems,
  }) = InvoiceIssuePressed;
}
