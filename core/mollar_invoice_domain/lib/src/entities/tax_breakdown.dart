// core/mollar_invoice_domain/lib/src/entities/tax_breakdown.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'tax_breakdown.freezed.dart';

/// Desglose fiscal por tipo de IVA.
///
/// Tax breakdown for a single IVA rate group within an invoice.
/// Computed at issuance time and stored as a canonical record.
/// Used in the Verifactu XML and hash computation.
@freezed
abstract class TaxBreakdown with _$TaxBreakdown {
  const factory TaxBreakdown({
    /// IVA type (general, reducido, superreducido, exento).
    required IvaType ivaType,

    /// Tax rate as percentage (21.0, 10.0, 4.0, 0.0).
    required double tipoImpositivo,

    /// Net amount (total before tax) for this rate group.
    required Money baseImponible,

    /// Tax amount for this rate group.
    required Money cuotaIva,
  }) = _TaxBreakdown;
}
