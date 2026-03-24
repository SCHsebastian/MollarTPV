import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

part 'rectificativa_state.freezed.dart';

@freezed
sealed class RectificativaState with _$RectificativaState {
  const factory RectificativaState.loading() = RectificativaLoading;

  const factory RectificativaState.chooseMethod({
    required Invoice original,
  }) = RectificativaChooseMethod;

  const factory RectificativaState.editItems({
    required Invoice original,
    required CorrectionMethod method,
    required List<InvoiceLineItem> lineItems,
  }) = RectificativaEditItems;

  const factory RectificativaState.enterAdjustment({
    required Invoice original,
    required CorrectionMethod method,
    @Default('') String description,
    @Default(0.0) double amount,
    @Default(IvaType.general) IvaType ivaType,
  }) = RectificativaEnterAdjustment;

  const factory RectificativaState.confirm({
    required Invoice original,
    required CorrectionMethod method,
    required List<InvoiceLineItem> lineItems,
    required InvoiceType rectificativaType,
    required String seriesPrefix,
    required double totalAmount,
  }) = RectificativaConfirm;

  const factory RectificativaState.processing() = RectificativaProcessing;

  const factory RectificativaState.success({
    required Invoice rectificativa,
  }) = RectificativaSuccess;

  const factory RectificativaState.error(String message) = RectificativaError;
}
