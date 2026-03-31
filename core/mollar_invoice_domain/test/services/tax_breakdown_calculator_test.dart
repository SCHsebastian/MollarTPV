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
        InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: Money.fromTrusted(25),
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].ivaType, IvaType.general);
      expect(result.breakdowns[0].tipoImpositivo, 21.0);
      expect(result.breakdowns[0].baseImponible, Money.fromTrusted(20.66));
      expect(result.breakdowns[0].cuotaIva, Money.fromTrusted(4.34));
      expect(result.totalAmount, Money.fromTrusted(25.00));
      expect(result.totalTax, Money.fromTrusted(4.34));
    });

    test('multiple items same IVA rate grouped', () {
      final items = [
        InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: Money.fromTrusted(25),
          ivaType: IvaType.general,
        ),
        InvoiceLineItem(
          description: 'Wash',
          quantity: 1,
          unitPrice: Money.fromTrusted(15),
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].baseImponible, Money.fromTrusted(33.06));
      expect(result.breakdowns[0].cuotaIva, Money.fromTrusted(6.94));
      expect(result.totalAmount, Money.fromTrusted(40.00));
      expect(result.totalTax, Money.fromTrusted(6.94));
    });

    test('multiple IVA rates produce separate breakdowns', () {
      final items = [
        InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: Money.fromTrusted(25),
          ivaType: IvaType.general,
        ),
        InvoiceLineItem(
          description: 'Bread',
          quantity: 2,
          unitPrice: Money.fromTrusted(1.50),
          ivaType: IvaType.superreducido,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 2);
      expect(result.totalAmount, Money.fromTrusted(28.00));

      final general = result.breakdowns.firstWhere(
        (b) => b.ivaType == IvaType.general,
      );
      final superred = result.breakdowns.firstWhere(
        (b) => b.ivaType == IvaType.superreducido,
      );

      expect(general.baseImponible, Money.fromTrusted(20.66));
      expect(general.cuotaIva, Money.fromTrusted(4.34));
      expect(superred.baseImponible, Money.fromTrusted(2.88));
      expect(superred.cuotaIva, Money.fromTrusted(0.12));
    });

    test('exento IVA has zero tax', () {
      final items = [
        InvoiceLineItem(
          description: 'Exempt item',
          quantity: 1,
          unitPrice: Money.fromTrusted(100),
          ivaType: IvaType.exento,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns.length, 1);
      expect(result.breakdowns[0].baseImponible, Money.fromTrusted(100.00));
      expect(result.breakdowns[0].cuotaIva, Money.fromTrusted(0.00));
      expect(result.totalTax, Money.fromTrusted(0.00));
    });

    test('quantity multiplies correctly', () {
      final items = [
        InvoiceLineItem(
          description: 'Coffee',
          quantity: 3,
          unitPrice: Money.fromTrusted(10),
          ivaType: IvaType.reducido,
        ),
      ];

      final result = calculator.calculate(items);

      expect(result.breakdowns[0].baseImponible, Money.fromTrusted(27.27));
      expect(result.breakdowns[0].cuotaIva, Money.fromTrusted(2.73));
      expect(result.totalAmount, Money.fromTrusted(30.00));
    });

    test('empty items returns empty breakdowns', () {
      final result = calculator.calculate([]);

      expect(result.breakdowns, isEmpty);
      expect(result.totalAmount, Money.fromTrusted(0.0));
      expect(result.totalTax, Money.fromTrusted(0.0));
    });

    test('base + cuota always equals group total (no rounding drift)', () {
      final items = [
        InvoiceLineItem(
          description: 'Item',
          quantity: 7,
          unitPrice: Money.fromTrusted(3.33),
          ivaType: IvaType.general,
        ),
      ];

      final result = calculator.calculate(items);
      const b = 0; // index alias
      final breakdown = result.breakdowns[b];

      const groupTotal = 7 * 3.33;
      expect(breakdown.baseImponible.value + breakdown.cuotaIva.value, groupTotal);
    });
  });
}
