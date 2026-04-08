import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_design_system/src/organisms/mollar_summary_card.dart';
import 'package:mollar_design_system/src/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('MollarSummaryCard', () {
    testWidgets('renders subtotal, tax lines, and total', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          MollarSummaryCard(
            subtotal: '€19.91',
            taxLines: const [
              (label: 'IVA 21%', amount: '€2.39'),
            ],
            total: '€22.30',
            totalLabel: 'TOTAL TO PAY',
            subtotalLabel: 'Subtotal',
            actionLabel: 'FINALIZAR VENTA',
            onAction: () {},
          ),
        ),
      );
      expect(find.text('€19.91'), findsOneWidget);
      expect(find.text('IVA 21%'), findsOneWidget);
      expect(find.text('€2.39'), findsOneWidget);
      expect(find.text('€22.30'), findsOneWidget);
      expect(find.text('FINALIZAR VENTA'), findsOneWidget);
    });

    testWidgets('renders multiple tax lines', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          MollarSummaryCard(
            subtotal: '€100.00',
            taxLines: const [
              (label: 'IVA 21%', amount: '€15.00'),
              (label: 'IVA 10%', amount: '€3.00'),
            ],
            total: '€118.00',
            totalLabel: 'TOTAL TO PAY',
            subtotalLabel: 'Subtotal',
            actionLabel: 'COBRAR',
            onAction: () {},
          ),
        ),
      );
      expect(find.text('IVA 21%'), findsOneWidget);
      expect(find.text('€15.00'), findsOneWidget);
      expect(find.text('IVA 10%'), findsOneWidget);
      expect(find.text('€3.00'), findsOneWidget);
    });

    testWidgets('calls onAction when button is tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestable(
          MollarSummaryCard(
            subtotal: '€10',
            taxLines: const [(label: 'IVA', amount: '€2')],
            total: '€12',
            totalLabel: 'TOTAL',
            subtotalLabel: 'Subtotal',
            actionLabel: 'PAY',
            onAction: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.text('PAY'));
      expect(tapped, isTrue);
    });
  });
}
