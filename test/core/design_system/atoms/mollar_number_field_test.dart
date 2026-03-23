import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_number_field.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, child: child)),
  ),
);

void main() {
  group('MollarNumberField', () {
    testWidgets('renders label and value', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarNumberField(label: 'Cantidad', value: '12'),
        ),
      );
      expect(find.text('CANTIDAD'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('shows error text when provided', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarNumberField(
            label: 'Cantidad',
            value: '0',
            errorText: 'Stock insuficiente',
          ),
        ),
      );
      expect(find.text('Stock insuficiente'), findsOneWidget);
    });

    testWidgets('calls onChanged', (tester) async {
      String? result;
      await tester.pumpWidget(
        buildTestable(
          MollarNumberField(
            label: 'Cantidad',
            value: '',
            onChanged: (v) => result = v,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '5');
      expect(result, '5');
    });
  });
}
