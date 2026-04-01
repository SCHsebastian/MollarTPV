import 'package:equatable/equatable.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Wizard step enum for [RectificativaState].
enum RectificativaStep {
  loading,
  chooseMethod,
  editItems,
  enterAdjustment,
  confirm,
  processing,
  success,
  failure,
}

/// Single Equatable data class state for [RectificativaBloc].
///
/// Replaces the former sealed class hierarchy. The [step] field tracks
/// the current wizard step. All data fields accumulated during the wizard
/// are always accessible.
class RectificativaState extends Equatable {
  const RectificativaState({
    this.step = RectificativaStep.loading,
    this.original,
    this.method,
    this.lineItems = const [],
    this.description = '',
    this.adjustmentAmount = 0.0,
    this.adjustmentIvaType = IvaType.general,
    this.rectificativaType,
    this.seriesPrefix,
    this.totalAmount,
    this.rectificativa,
    this.error,
  });

  final RectificativaStep step;
  final Invoice? original;
  final CorrectionMethod? method;
  final List<InvoiceLineItem> lineItems;
  final String description;
  final double adjustmentAmount;
  final IvaType adjustmentIvaType;
  final InvoiceType? rectificativaType;
  final String? seriesPrefix;
  final Money? totalAmount;
  final Invoice? rectificativa;
  final Failure? error;

  bool get isLoading =>
      step == RectificativaStep.loading || step == RectificativaStep.processing;

  RectificativaState copyWith({
    RectificativaStep? step,
    Invoice? original,
    CorrectionMethod? method,
    List<InvoiceLineItem>? lineItems,
    String? description,
    double? adjustmentAmount,
    IvaType? adjustmentIvaType,
    InvoiceType? rectificativaType,
    String? seriesPrefix,
    Money? totalAmount,
    Invoice? rectificativa,
    Failure? error,
  }) => RectificativaState(
    step: step ?? this.step,
    original: original ?? this.original,
    method: method ?? this.method,
    lineItems: lineItems ?? this.lineItems,
    description: description ?? this.description,
    adjustmentAmount: adjustmentAmount ?? this.adjustmentAmount,
    adjustmentIvaType: adjustmentIvaType ?? this.adjustmentIvaType,
    rectificativaType: rectificativaType ?? this.rectificativaType,
    seriesPrefix: seriesPrefix ?? this.seriesPrefix,
    totalAmount: totalAmount ?? this.totalAmount,
    rectificativa: rectificativa ?? this.rectificativa,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    step,
    original,
    method,
    lineItems,
    description,
    adjustmentAmount,
    adjustmentIvaType,
    rectificativaType,
    seriesPrefix,
    totalAmount,
    rectificativa,
    error,
  ];
}
