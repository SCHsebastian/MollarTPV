import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/molecules/mollar_product_card.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: SizedBox(width: 200, height: 300, child: child),
  ),
);

void main() {
  group('MollarProductCard', () {
    testWidgets('renders title, subtitle, and price', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          MollarProductCard(
            title: 'Aceite de Oliva',
            subtitle: 'Picual • 500ml',
            price: '€12.50',
            image: const Icon(Icons.local_dining),
            onTap: () {},
          ),
        ),
      );
      expect(find.text('Aceite de Oliva'), findsOneWidget);
      expect(find.text('Picual • 500ml'), findsOneWidget);
      expect(find.text('€12.50'), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestable(
          MollarProductCard(
            title: 'Product',
            subtitle: 'Sub',
            price: '€1',
            image: const Icon(Icons.star),
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.text('Product'));
      expect(tapped, isTrue);
    });

    testWidgets('truncates long title with ellipsis', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          MollarProductCard(
            title: 'A very long product name that should be truncated',
            subtitle: 'Sub',
            price: '€1',
            image: const Icon(Icons.star),
            onTap: () {},
          ),
        ),
      );
      final text = tester.widget<Text>(
        find.text(
          'A very long product name that should be truncated',
        ),
      );
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    });
  });
}
