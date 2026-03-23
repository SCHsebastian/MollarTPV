import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_list_event.freezed.dart';

/// Events dispatched to [InvoiceListBloc].
@freezed
sealed class InvoiceListEvent with _$InvoiceListEvent {
  const factory InvoiceListEvent.fetchInvoices() = FetchInvoicesEvent;

  const factory InvoiceListEvent.filterByDate(DateTimeRange dateRange) =
      FilterByDateEvent;

  const factory InvoiceListEvent.filterByStatus(List<InvoiceStatus> statuses) =
      FilterByStatusEvent;

  const factory InvoiceListEvent.clearFilters() = ClearFiltersEvent;

  const factory InvoiceListEvent.selectInvoice(String invoiceId) =
      SelectInvoiceEvent;
}
