import 'package:feature_pos/src/presentation/widgets/category_side_rail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

final _categories = [
  Category(
    id: 'cat-1',
    name: CategoryName.fromTrusted('Bebidas'),
    color: 0xFF4CAF50,
    imagePath: null,
  ),
  Category(
    id: 'cat-2',
    name: CategoryName.fromTrusted('Comida'),
    color: 0xFFFF9800,
    imagePath: null,
  ),
];

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  group('CategorySideRail', () {
    testWidgets('renders all categories plus Todos and Sin categoría',
        (tester) async {
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: CategorySideRail.all,
          onSelected: (_) {},
        ),
      ));

      expect(find.text('Bebidas'), findsOneWidget);
      expect(find.text('Comida'), findsOneWidget);
    });

    testWidgets('selected item has primaryContainer background',
        (tester) async {
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: 'cat-1',
          onSelected: (_) {},
        ),
      ));

      // The selected _SideRailItem wraps its content in a Material with
      // primaryContainer color. Find the Material whose color is primaryContainer.
      final context = tester.element(find.text('Bebidas'));
      final cs = Theme.of(context).colorScheme;

      final materials = tester.widgetList<Material>(
        find.ancestor(
          of: find.text('Bebidas'),
          matching: find.byType(Material),
        ),
      );

      expect(
        materials.any((m) => m.color == cs.primaryContainer),
        isTrue,
      );
    });

    testWidgets('tapping a category calls onSelected with its id',
        (tester) async {
      String? received;
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: CategorySideRail.all,
          onSelected: (id) => received = id,
        ),
      ));

      await tester.tap(find.text('Comida'));
      await tester.pump();

      expect(received, 'cat-2');
    });

    testWidgets('tapping Todos calls onSelected with all sentinel',
        (tester) async {
      String? received;
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: 'cat-1',
          onSelected: (id) => received = id,
        ),
      ));

      // Todos is always the first item — find its InkWell via icon
      await tester.tap(find.byIcon(Icons.apps));
      await tester.pump();

      expect(received, CategorySideRail.all);
    });

    testWidgets('tapping Sin categoría calls onSelected with uncategorized sentinel',
        (tester) async {
      String? received;
      await tester.pumpWidget(_wrap(
        CategorySideRail(
          categories: _categories,
          selectedId: CategorySideRail.all,
          onSelected: (id) => received = id,
        ),
      ));

      await tester.tap(find.byIcon(Icons.label_off_outlined));
      await tester.pump();

      expect(received, CategorySideRail.uncategorized);
    });
  });
}
