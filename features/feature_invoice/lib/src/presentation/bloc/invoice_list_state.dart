import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Status enum for [InvoiceListState].
enum InvoiceListStatus { initial, loading, success, failure }

/// Single Equatable data class state for [InvoiceListBloc].
///
/// Replaces the former sealed class hierarchy. All data fields are always
/// accessible, which enables the stale-data-while-reloading pattern.
class InvoiceListState extends Equatable {
  const InvoiceListState({
    this.status = InvoiceListStatus.initial,
    this.invoices = const [],
    this.selectedInvoiceId,
    this.dateFilter,
    this.statusFilter = const [],
    this.error,
  });

  final InvoiceListStatus status;
  final List<Invoice> invoices;
  final String? selectedInvoiceId;
  final DateTimeRange? dateFilter;
  final List<InvoiceStatus> statusFilter;
  final Failure? error;

  bool get isLoading => status == InvoiceListStatus.loading;

  InvoiceListState copyWith({
    InvoiceListStatus? status,
    List<Invoice>? invoices,
    String? selectedInvoiceId,
    DateTimeRange? dateFilter,
    List<InvoiceStatus>? statusFilter,
    Failure? error,
  }) => InvoiceListState(
    status: status ?? this.status,
    invoices: invoices ?? this.invoices,
    selectedInvoiceId: selectedInvoiceId ?? this.selectedInvoiceId,
    dateFilter: dateFilter ?? this.dateFilter,
    statusFilter: statusFilter ?? this.statusFilter,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    invoices,
    selectedInvoiceId,
    dateFilter,
    statusFilter,
    error,
  ];
}
