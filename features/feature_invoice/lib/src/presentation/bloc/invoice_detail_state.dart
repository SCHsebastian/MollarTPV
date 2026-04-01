import 'package:equatable/equatable.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Status enum for the main loading lifecycle of [InvoiceDetailState].
enum InvoiceDetailStatus { initial, loading, success, failure }

/// Status enum for in-flight actions (void, export, reprint).
enum ActionStatus { idle, inProgress, success }

/// Single Equatable data class state for [InvoiceDetailBloc].
///
/// Replaces the former sealed class hierarchy. The [status] field tracks
/// the main data loading lifecycle, while [actionStatus] tracks overlay
/// actions such as voiding or exporting.
class InvoiceDetailState extends Equatable {
  const InvoiceDetailState({
    this.status = InvoiceDetailStatus.initial,
    this.invoice,
    this.nif = '',
    this.actionStatus = ActionStatus.idle,
    this.actionMessage,
    this.error,
  });

  final InvoiceDetailStatus status;
  final Invoice? invoice;
  final String nif;
  final ActionStatus actionStatus;
  final String? actionMessage;
  final Failure? error;

  bool get isLoading => status == InvoiceDetailStatus.loading;
  bool get isActionInProgress => actionStatus == ActionStatus.inProgress;

  InvoiceDetailState copyWith({
    InvoiceDetailStatus? status,
    Invoice? invoice,
    String? nif,
    ActionStatus? actionStatus,
    String? actionMessage,
    Failure? error,
  }) => InvoiceDetailState(
    status: status ?? this.status,
    invoice: invoice ?? this.invoice,
    nif: nif ?? this.nif,
    actionStatus: actionStatus ?? this.actionStatus,
    actionMessage: actionMessage ?? this.actionMessage,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    invoice,
    nif,
    actionStatus,
    actionMessage,
    error,
  ];
}
