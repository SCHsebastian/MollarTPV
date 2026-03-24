import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

part 'rectificativa_event.freezed.dart';

@freezed
sealed class RectificativaEvent with _$RectificativaEvent {
  /// Load the original invoice data.
  const factory RectificativaEvent.loadOriginal(String invoiceId) =
      RectificativaLoadOriginal;

  /// User selected correction method (step 1 → step 2).
  const factory RectificativaEvent.methodChosen(CorrectionMethod method) =
      RectificativaMethodChosen;

  /// User updated line items (step 2 sustitución).
  const factory RectificativaEvent.lineItemsUpdated(
    List<InvoiceLineItem> items,
  ) = RectificativaLineItemsUpdated;

  /// User updated adjustment in diferencias mode.
  const factory RectificativaEvent.adjustmentUpdated({
    required String description,
    required double amount,
    required IvaType ivaType,
  }) = RectificativaAdjustmentUpdated;

  /// User goes to confirmation (step 2 → step 3).
  const factory RectificativaEvent.proceedToConfirm() =
      RectificativaProceedToConfirm;

  /// User confirms and submits (step 3).
  const factory RectificativaEvent.confirmed(List<PaymentEntry> payments) =
      RectificativaConfirmed;

  /// User goes back one step.
  const factory RectificativaEvent.backPressed() = RectificativaBackPressed;
}
