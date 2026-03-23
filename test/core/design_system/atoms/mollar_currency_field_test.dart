import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_currency_field.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, child: child)),
  ),
);

void main() {
  group('MollarCurrencyField', () {
    testWidgets('renders label and euro prefix', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarCurrencyField(label: 'Precio', value: '4.50'),
        ),
      );
      expect(find.text('PRECIO'), findsOneWidget);
      expect(find.text('€'), findsOneWidget);
    });

    testWidgets('displays the value', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarCurrencyField(label: 'Precio', value: '12.99'),
        ),
      );
      expect(find.text('12.99'), findsOneWidget);
    });

    testWidgets('shows error text when provided', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarCurrencyField(
            label: 'Precio',
            value: '0',
            errorText: 'Precio inválido',
          ),
        ),
      );
      expect(find.text('Precio inválido'), findsOneWidget);
    });

    testWidgets('calls onChanged when text is entered', (tester) async {
      String? result;
      await tester.pumpWidget(
        buildTestable(
          MollarCurrencyField(
            label: 'Precio',
            value: '',
            onChanged: (v) => result = v,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '9.99');
      expect(result, '9.99');
    });
  });
}
