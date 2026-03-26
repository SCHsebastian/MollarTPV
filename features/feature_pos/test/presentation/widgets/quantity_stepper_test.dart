import 'package:feature_pos/src/presentation/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuantityStepper', () {
    testWidgets('single tap on + calls onIncrement with 1',
        (tester) async {
      int? received;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 3,
            onIncrement: (v) => received = v,
            onDecrement: (_) {},
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.add));
      expect(received, 1);
    });

    testWidgets('single tap on - calls onDecrement with 1',
        (tester) async {
      int? received;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 3,
            onIncrement: (_) {},
            onDecrement: (v) => received = v,
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.remove));
      expect(received, 1);
    });

    testWidgets('displays the current quantity', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 7,
            onIncrement: (_) {},
            onDecrement: (_) {},
          ),
        ),
      ));

      expect(find.text('7'), findsOneWidget);
    });

    testWidgets(
        'buttons use InkWell with onTap wired (no fixed-size Container)',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            quantity: 1,
            onIncrement: (_) {},
            onDecrement: (_) {},
          ),
        ),
      ));

      // InkWell present and interactive (onTap != null means ripple works)
      final inkWells = tester.widgetList<InkWell>(find.byType(InkWell));
      expect(inkWells.any((w) => w.onTap != null), isTrue);
    });
  });
}
