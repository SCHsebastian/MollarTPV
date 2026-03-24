import 'package:freezed_annotation/freezed_annotation.dart';

part 'invoice_detail_event.freezed.dart';

/// Events dispatched to [InvoiceDetailBloc].
@freezed
sealed class InvoiceDetailEvent with _$InvoiceDetailEvent {
  const factory InvoiceDetailEvent.fetchInvoice(String invoiceId) =
      FetchInvoiceEvent;

  const factory InvoiceDetailEvent.voidInvoice() = VoidInvoiceDetailEvent;

  const factory InvoiceDetailEvent.exportToPdf() = ExportToPdfEvent;

  const factory InvoiceDetailEvent.reprintReceipt() = ReprintReceiptEvent;
}
