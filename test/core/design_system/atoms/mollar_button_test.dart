import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_button.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  group('MollarButton', () {
    testWidgets('renders label text', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          MollarButton(
            label: 'COBRAR',
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('COBRAR'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestable(
          MollarButton(
            label: 'TAP ME',
            onPressed: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.text('TAP ME'));
      expect(tapped, isTrue);
    });

    testWidgets('does not respond when disabled', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarButton(
            label: 'DISABLED',
            onPressed: null,
          ),
        ),
      );
      // FilledButton with null onPressed should be disabled
      final button = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('renders icon when provided', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          MollarButton(
            label: 'ADD',
            onPressed: () {},
            icon: Icons.add,
          ),
        ),
      );
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('renders all three variants without error', (tester) async {
      for (final variant in MollarButtonVariant.values) {
        await tester.pumpWidget(
          buildTestable(
            MollarButton(
              label: 'TEST',
              onPressed: () {},
              variant: variant,
            ),
          ),
        );
        expect(find.text('TEST'), findsOneWidget);
      }
    });
  });
}
