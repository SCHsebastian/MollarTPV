// core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart

import 'dart:math';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/tax_breakdown.dart';

/// Result of a tax breakdown calculation.
class TaxBreakdownResult {
  const TaxBreakdownResult({
    required this.breakdowns,
    required this.totalAmount,
    required this.totalTax,
  });

  final List<TaxBreakdown> breakdowns;
  final double totalAmount;
  final double totalTax;
}

/// Pure domain service that computes the Verifactu desglose from line items.
///
/// Groups line items by IVA rate, then extracts the net base and tax amount
/// from each group's tax-inclusive total. Uses banker's rounding per group.
class TaxBreakdownCalculator {
  const TaxBreakdownCalculator();

  /// Computes tax breakdowns from [lineItems].
  ///
  /// Prices are tax-inclusive (PVP). The desglose extracts net amounts.
  TaxBreakdownResult calculate(List<InvoiceLineItem> lineItems) {
    if (lineItems.isEmpty) {
      return const TaxBreakdownResult(
        breakdowns: [],
        totalAmount: 0,
        totalTax: 0,
      );
    }

    // Group by IVA type.
    final groups = <IvaType, double>{};
    for (final item in lineItems) {
      final lineTotal = item.unitPrice * item.quantity;
      groups.update(
        item.ivaType,
        (existing) => existing + lineTotal,
        ifAbsent: () => lineTotal,
      );
    }

    final breakdowns = <TaxBreakdown>[];
    var totalTax = 0.0;
    var totalAmount = 0.0;

    for (final entry in groups.entries) {
      final ivaType = entry.key;
      final groupTotal = entry.value;
      final rate = ivaType.rate;

      final double baseImponible;
      final double cuotaIva;

      if (rate == 0) {
        baseImponible = _bankersRound(groupTotal, 2);
        cuotaIva = 0.0;
      } else {
        baseImponible = _bankersRound(groupTotal / (1 + rate / 100), 2);
        cuotaIva = _bankersRound(groupTotal - baseImponible, 2);
      }

      breakdowns.add(
        TaxBreakdown(
          ivaType: ivaType,
          tipoImpositivo: rate,
          baseImponible: baseImponible,
          cuotaIva: cuotaIva,
        ),
      );

      totalTax += cuotaIva;
      totalAmount += groupTotal;
    }

    return TaxBreakdownResult(
      breakdowns: breakdowns,
      totalAmount: totalAmount,
      totalTax: totalTax,
    );
  }

  /// Banker's rounding (round half to even) to [decimals] places.
  static double _bankersRound(double value, int decimals) {
    final factor = pow(10, decimals) as int;
    final shifted = value * factor;
    final truncated = shifted.truncateToDouble();
    final remainder = (shifted - truncated).abs();

    // Use tolerance for floating-point comparison
    if ((remainder - 0.5).abs() < 1e-10) {
      // Round to even
      if (truncated.toInt().isEven) {
        return truncated / factor;
      } else {
        return (truncated + (shifted >= 0 ? 1 : -1)) / factor;
      }
    }
    return shifted.roundToDouble() / factor;
  }
}
