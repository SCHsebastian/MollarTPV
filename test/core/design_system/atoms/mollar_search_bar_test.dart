import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_search_bar.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  group('MollarSearchBar', () {
    testWidgets('renders hint text', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarSearchBar(hint: 'Buscar producto...'),
        ),
      );
      expect(find.text('Buscar producto...'), findsOneWidget);
    });

    testWidgets('renders search icon', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          const MollarSearchBar(hint: 'Search'),
        ),
      );
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('calls onChanged when text is entered', (tester) async {
      String? result;
      await tester.pumpWidget(
        buildTestable(
          MollarSearchBar(
            hint: 'Search',
            onChanged: (v) => result = v,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'vino');
      expect(result, 'vino');
    });

    testWidgets('uses external controller', (tester) async {
      final controller = TextEditingController(text: 'initial');
      await tester.pumpWidget(
        buildTestable(
          MollarSearchBar(hint: 'Search', controller: controller),
        ),
      );
      expect(find.text('initial'), findsOneWidget);
      controller.dispose();
    });
  });
}
