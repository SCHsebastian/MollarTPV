import 'package:feature_invoice/src/presentation/widgets/payment_numpad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  group('PaymentNumpad — quick presets', () {
    testWidgets('preset buttons 20€, 50€, 100€ are visible',
        (tester) async {
      await tester.pumpWidget(_wrap(
        PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
          onQuickAmount: (_) {},
        ),
      ));

      expect(find.text('20 €'), findsOneWidget);
      expect(find.text('50 €'), findsOneWidget);
      expect(find.text('100 €'), findsOneWidget);
    });

    testWidgets('preset buttons are hidden when onQuickAmount is null',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
        ),
      ));

      expect(find.text('20 €'), findsNothing);
      expect(find.text('50 €'), findsNothing);
      expect(find.text('100 €'), findsNothing);
    });

    testWidgets('tapping 50€ calls onQuickAmount(50.0)', (tester) async {
      double? received;
      await tester.pumpWidget(_wrap(
        PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
          onQuickAmount: (v) => received = v,
        ),
      ));

      await tester.ensureVisible(find.text('50 €'));
      await tester.tap(find.text('50 €'));
      await tester.pump();

      expect(received, 50.0);
    });

    testWidgets('tapping 100€ calls onQuickAmount(100.0)',
        (tester) async {
      double? received;
      await tester.pumpWidget(_wrap(
        PaymentNumpad(
          currentInput: '',
          label: 'Efectivo entregado',
          onQuickAmount: (v) => received = v,
        ),
      ));

      await tester.ensureVisible(find.text('100 €'));
      await tester.tap(find.text('100 €'));
      await tester.pump();

      expect(received, 100.0);
    });
  });
}
