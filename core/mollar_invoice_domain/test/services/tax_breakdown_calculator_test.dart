// core/mollar_invoice_domain/test/services/tax_breakdown_calculator_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  late TaxBreakdownCalculator calculator;

  setUp(() {
    calculator = const TaxBreakdownCalculator();
  });

  group('TaxBreakdownCalculator', () {
    test('single item with 21% IVA', () {
      final items = [
        const InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25,
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].ivaType, IvaType.general);
      expect(result.breakdowns[0].tipoImpositivo, 21.0);
      expect(result.breakdowns[0].baseImponible, 20.66);
      expect(result.breakdowns[0].cuotaIva, 4.34);
      expect(result.totalAmount, 25.00);
      expect(result.totalTax, 4.34);
    });

    test('multiple items same IVA rate grouped', () {
      final items = [
        const InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25,
          ivaType: IvaType.general,
        ),
        const InvoiceLineItem(
          description: 'Wash',
          quantity: 1,
          unitPrice: 15,
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].baseImponible, 33.06);
      expect(result.breakdowns[0].cuotaIva, 6.94);
      expect(result.totalAmount, 40.00);
      expect(result.totalTax, 6.94);
    });

    test('multiple IVA rates produce separate breakdowns', () {
      final items = [
        const InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: 25,
          ivaType: IvaType.general,
        ),
        const InvoiceLineItem(
          description: 'Bread',
          quantity: 2,
          unitPrice: 1.50,
          ivaType: IvaType.superreducido,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 2);
      expect(result.totalAmount, 28.00);

      final general = result.breakdowns.firstWhere(
        (b) => b.ivaType == IvaType.general,
      );
      final superred = result.breakdowns.firstWhere(
        (b) => b.ivaType == IvaType.superreducido,
      );

      expect(general.baseImponible, 20.66);
      expect(general.cuotaIva, 4.34);
      expect(superred.baseImponible, 2.88);
      expect(superred.cuotaIva, 0.12);
    });

    test('exento IVA has zero tax', () {
      final items = [
        const InvoiceLineItem(
          description: 'Exempt item',
          quantity: 1,
          unitPrice: 100,
          ivaType: IvaType.exento,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].baseImponible, 100.00);
      expect(result.breakdowns[0].cuotaIva, 0.00);
      expect(result.totalTax, 0.00);
    });

    test('quantity multiplies correctly', () {
      final items = [
        const InvoiceLineItem(
          description: 'Coffee',
          quantity: 3,
          unitPrice: 10,
          ivaType: IvaType.reducido,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns[0].baseImponible, 27.27);
      expect(result.breakdowns[0].cuotaIva, 2.73);
      expect(result.totalAmount, 30.00);
    });

    test('empty items returns empty breakdowns', () {
      final result = calculator.calculate([]);

      expect(result.breakdowns, isEmpty);
      expect(result.totalAmount, 0.0);
      expect(result.totalTax, 0.0);
    });

    test('base + cuota always equals group total (no rounding drift)', () {
      final items = [
        const InvoiceLineItem(
          description: 'Item',
          quantity: 7,
          unitPrice: 3.33,
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);
      const b = 0; // index alias
      final breakdown = result.breakdowns[b];

      const groupTotal = 7 * 3.33;
      expect(breakdown.baseImponible + breakdown.cuotaIva, groupTotal);
    });
  });
}
