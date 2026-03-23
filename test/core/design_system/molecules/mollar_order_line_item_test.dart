import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/molecules/mollar_order_line_item.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  group('MollarOrderLineItem', () {
    testWidgets('renders all text fields', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarOrderLineItem(
            title: 'Tapa de Jamón',
            subtitle: 'Cocina • Mesa 04',
            price: '€8.90',
            quantity: 2,
            icon: Icons.restaurant_menu,
          ),
        ),
      );
      expect(find.text('Tapa de Jamón'), findsOneWidget);
      expect(find.text('COCINA • MESA 04'), findsOneWidget);
      expect(find.text('€8.90'), findsOneWidget);
      expect(find.text('x2'), findsOneWidget);
    });

    testWidgets('renders the icon', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarOrderLineItem(
            title: 'Item',
            subtitle: 'Sub',
            price: '€1',
            quantity: 1,
            icon: Icons.wine_bar,
          ),
        ),
      );
      expect(find.byIcon(Icons.wine_bar), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestable(
          MollarOrderLineItem(
            title: 'Item',
            subtitle: 'Sub',
            price: '€1',
            quantity: 1,
            icon: Icons.star,
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.text('Item'));
      expect(tapped, isTrue);
    });
  });
}
