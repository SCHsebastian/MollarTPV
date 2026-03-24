import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

part 'invoice_list_state.freezed.dart';

/// Immutable states emitted by [InvoiceListBloc].
@freezed
sealed class InvoiceListState with _$InvoiceListState {
  const factory InvoiceListState.initial() = InvoiceListInitial;

  const factory InvoiceListState.loading() = InvoiceListLoading;

  const factory InvoiceListState.loaded({
    required List<Invoice> invoices,
    String? selectedInvoiceId,
    DateTimeRange? dateFilter,
    @Default([]) List<InvoiceStatus> statusFilter,
  }) = InvoiceListLoaded;

  const factory InvoiceListState.error(Failure failure) = InvoiceListError;
}
