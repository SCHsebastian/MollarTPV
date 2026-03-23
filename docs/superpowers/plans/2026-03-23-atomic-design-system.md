# Atomic Design System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build 7 reusable Flutter widgets (atoms/molecules/organisms) following the Stitch UI Kit design.

**Architecture:** Atomic Design inside `lib/core/design_system/`. All widgets are generic (primitive params), use `Theme.of(context)` for styling, and follow TDD with widget tests.

**Tech Stack:** Flutter, Material 3, google_fonts, flutter_test

**Spec:** `docs/superpowers/specs/2026-03-23-atomic-design-system-design.md`

---

### Task 1: MollarButton (Atom)

**Files:**
- Create: `lib/core/design_system/atoms/mollar_button.dart`
- Test: `test/core/design_system/atoms/mollar_button_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/atoms/mollar_button_test.dart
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
      await tester.pumpWidget(buildTestable(
        MollarButton(
          label: 'COBRAR',
          onPressed: () {},
        ),
      ));
      expect(find.text('COBRAR'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestable(
        MollarButton(
          label: 'TAP ME',
          onPressed: () => tapped = true,
        ),
      ));
      await tester.tap(find.text('TAP ME'));
      expect(tapped, isTrue);
    });

    testWidgets('does not call onPressed when disabled', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestable(
        MollarButton(
          label: 'DISABLED',
          onPressed: null,
        ),
      ));
      await tester.tap(find.text('DISABLED'));
      expect(tapped, isFalse);
    });

    testWidgets('renders icon when provided', (tester) async {
      await tester.pumpWidget(buildTestable(
        MollarButton(
          label: 'ADD',
          onPressed: () {},
          icon: Icons.add,
        ),
      ));
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('renders all three variants without error',
        (tester) async {
      for (final variant in MollarButtonVariant.values) {
        await tester.pumpWidget(buildTestable(
          MollarButton(
            label: 'TEST',
            onPressed: () {},
            variant: variant,
          ),
        ));
        expect(find.text('TEST'), findsOneWidget);
      }
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/atoms/mollar_button_test.dart`
Expected: FAIL — `MollarButton` not found

- [ ] **Step 3: Implement MollarButton**

```dart
// lib/core/design_system/atoms/mollar_button.dart
import 'package:flutter/material.dart';

enum MollarButtonVariant { primary, tonal, outlined }

class MollarButton extends StatelessWidget {
  const MollarButton({
    required this.label,
    required this.onPressed,
    this.variant = MollarButtonVariant.primary,
    this.icon,
    this.height = 48,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final MollarButtonVariant variant;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return switch (variant) {
      MollarButtonVariant.primary => _buildFilled(
          context,
          bg: colors.secondary,
          fg: colors.onSecondary,
        ),
      MollarButtonVariant.tonal => _buildFilled(
          context,
          bg: colors.primaryContainer,
          fg: colors.onPrimaryContainer,
        ),
      MollarButtonVariant.outlined => _buildOutlined(context),
    };
  }

  Widget _buildFilled(
    BuildContext context, {
    required Color bg,
    required Color fg,
  }) {
    final style = FilledButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      minimumSize: Size.fromHeight(height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
      disabledBackgroundColor: bg.withValues(alpha: 0.5),
    );

    return icon != null
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: Text(label),
            style: style,
          )
        : FilledButton(
            onPressed: onPressed,
            style: style,
            child: Text(label),
          );
  }

  Widget _buildOutlined(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = OutlinedButton.styleFrom(
      foregroundColor: colors.onSurface,
      minimumSize: Size.fromHeight(height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: BorderSide(color: colors.outlineVariant),
      textStyle: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );

    return icon != null
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: Text(label),
            style: style,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: style,
            child: Text(label),
          );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/atoms/mollar_button_test.dart`
Expected: All 5 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/atoms/mollar_button.dart test/core/design_system/atoms/mollar_button_test.dart
git commit -m "feat(design-system): add MollarButton atom with primary/tonal/outlined variants"
```

---

### Task 2: MollarSearchBar (Atom)

**Files:**
- Create: `lib/core/design_system/atoms/mollar_search_bar.dart`
- Test: `test/core/design_system/atoms/mollar_search_bar_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/atoms/mollar_search_bar_test.dart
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
      await tester.pumpWidget(buildTestable(
        const MollarSearchBar(hint: 'Buscar producto...'),
      ));
      expect(find.text('Buscar producto...'), findsOneWidget);
    });

    testWidgets('renders search icon', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarSearchBar(hint: 'Search'),
      ));
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('calls onChanged when text is entered', (tester) async {
      String? result;
      await tester.pumpWidget(buildTestable(
        MollarSearchBar(
          hint: 'Search',
          onChanged: (v) => result = v,
        ),
      ));
      await tester.enterText(find.byType(TextField), 'vino');
      expect(result, 'vino');
    });

    testWidgets('uses external controller', (tester) async {
      final controller = TextEditingController(text: 'initial');
      await tester.pumpWidget(buildTestable(
        MollarSearchBar(hint: 'Search', controller: controller),
      ));
      expect(find.text('initial'), findsOneWidget);
      controller.dispose();
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/atoms/mollar_search_bar_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement MollarSearchBar**

```dart
// lib/core/design_system/atoms/mollar_search_bar.dart
import 'package:flutter/material.dart';

class MollarSearchBar extends StatelessWidget {
  const MollarSearchBar({
    required this.hint,
    this.onChanged,
    this.controller,
    super.key,
  });

  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(Icons.search, color: colors.outline),
          filled: true,
          fillColor: colors.surfaceContainerLowest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colors.primary,
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/atoms/mollar_search_bar_test.dart`
Expected: All 4 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/atoms/mollar_search_bar.dart test/core/design_system/atoms/mollar_search_bar_test.dart
git commit -m "feat(design-system): add MollarSearchBar atom with search icon and focus ring"
```

---

### Task 3: MollarCurrencyField (Atom)

**Files:**
- Create: `lib/core/design_system/atoms/mollar_currency_field.dart`
- Test: `test/core/design_system/atoms/mollar_currency_field_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/atoms/mollar_currency_field_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_currency_field.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );

void main() {
  group('MollarCurrencyField', () {
    testWidgets('renders label and euro prefix', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarCurrencyField(label: 'Precio', value: '4.50'),
      ));
      expect(find.text('Precio'), findsOneWidget);
      expect(find.text('€'), findsOneWidget);
    });

    testWidgets('displays the value', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarCurrencyField(label: 'Precio', value: '12.99'),
      ));
      expect(find.text('12.99'), findsOneWidget);
    });

    testWidgets('shows error text when provided', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarCurrencyField(
          label: 'Precio',
          value: '0',
          errorText: 'Precio inválido',
        ),
      ));
      expect(find.text('Precio inválido'), findsOneWidget);
    });

    testWidgets('calls onChanged when text is entered', (tester) async {
      String? result;
      await tester.pumpWidget(buildTestable(
        MollarCurrencyField(
          label: 'Precio',
          value: '',
          onChanged: (v) => result = v,
        ),
      ));
      await tester.enterText(find.byType(TextField), '9.99');
      expect(result, '9.99');
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/atoms/mollar_currency_field_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement MollarCurrencyField**

```dart
// lib/core/design_system/atoms/mollar_currency_field.dart
import 'package:flutter/material.dart';

class MollarCurrencyField extends StatelessWidget {
  const MollarCurrencyField({
    required this.label,
    required this.value,
    this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;
  final String value;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  bool get _hasError => errorText != null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            color: _hasError ? colors.error : colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: TextField(
            controller: TextEditingController(text: value),
            onChanged: onChanged,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: Text(
                  '€',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.outline,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
              filled: true,
              fillColor: _hasError
                  ? colors.errorContainer.withValues(alpha: 0.2)
                  : colors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _hasError
                      ? colors.error.withValues(alpha: 0.5)
                      : colors.outlineVariant.withValues(alpha: 0.3),
                  width: _hasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _hasError ? colors.error : colors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        if (_hasError) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: textTheme.labelSmall?.copyWith(
              color: colors.error,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/atoms/mollar_currency_field_test.dart`
Expected: All 4 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/atoms/mollar_currency_field.dart test/core/design_system/atoms/mollar_currency_field_test.dart
git commit -m "feat(design-system): add MollarCurrencyField atom with euro prefix and error state"
```

---

### Task 4: MollarNumberField (Atom)

**Files:**
- Create: `lib/core/design_system/atoms/mollar_number_field.dart`
- Test: `test/core/design_system/atoms/mollar_number_field_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/atoms/mollar_number_field_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_number_field.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );

void main() {
  group('MollarNumberField', () {
    testWidgets('renders label and value', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarNumberField(label: 'Cantidad', value: '12'),
      ));
      expect(find.text('CANTIDAD'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('shows error text when provided', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarNumberField(
          label: 'Cantidad',
          value: '0',
          errorText: 'Stock insuficiente',
        ),
      ));
      expect(find.text('Stock insuficiente'), findsOneWidget);
    });

    testWidgets('calls onChanged', (tester) async {
      String? result;
      await tester.pumpWidget(buildTestable(
        MollarNumberField(
          label: 'Cantidad',
          value: '',
          onChanged: (v) => result = v,
        ),
      ));
      await tester.enterText(find.byType(TextField), '5');
      expect(result, '5');
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/atoms/mollar_number_field_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement MollarNumberField**

```dart
// lib/core/design_system/atoms/mollar_number_field.dart
import 'package:flutter/material.dart';

class MollarNumberField extends StatelessWidget {
  const MollarNumberField({
    required this.label,
    required this.value,
    this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;
  final String value;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  bool get _hasError => errorText != null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            color: _hasError ? colors.error : colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: TextField(
            controller: TextEditingController(text: value),
            onChanged: onChanged,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _hasError
                  ? colors.errorContainer.withValues(alpha: 0.2)
                  : colors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _hasError
                      ? colors.error.withValues(alpha: 0.5)
                      : colors.outlineVariant.withValues(alpha: 0.3),
                  width: _hasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _hasError ? colors.error : colors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        if (_hasError) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: textTheme.labelSmall?.copyWith(
              color: colors.error,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/atoms/mollar_number_field_test.dart`
Expected: All 3 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/atoms/mollar_number_field.dart test/core/design_system/atoms/mollar_number_field_test.dart
git commit -m "feat(design-system): add MollarNumberField atom with centered input and error state"
```

---

### Task 5: MollarProductCard (Molecule)

**Files:**
- Create: `lib/core/design_system/molecules/mollar_product_card.dart`
- Test: `test/core/design_system/molecules/mollar_product_card_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/molecules/mollar_product_card_test.dart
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
      await tester.pumpWidget(buildTestable(
        MollarProductCard(
          title: 'Aceite de Oliva',
          subtitle: 'Picual • 500ml',
          price: '€12.50',
          image: const Icon(Icons.local_dining),
          onTap: () {},
        ),
      ));
      expect(find.text('Aceite de Oliva'), findsOneWidget);
      expect(find.text('Picual • 500ml'), findsOneWidget);
      expect(find.text('€12.50'), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestable(
        MollarProductCard(
          title: 'Product',
          subtitle: 'Sub',
          price: '€1',
          image: const Icon(Icons.star),
          onTap: () => tapped = true,
        ),
      ));
      await tester.tap(find.text('Product'));
      expect(tapped, isTrue);
    });

    testWidgets('truncates long title with ellipsis', (tester) async {
      await tester.pumpWidget(buildTestable(
        MollarProductCard(
          title: 'A very long product name that should be truncated',
          subtitle: 'Sub',
          price: '€1',
          image: const Icon(Icons.star),
          onTap: () {},
        ),
      ));
      final text = tester.widget<Text>(find.text(
        'A very long product name that should be truncated',
      ));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/molecules/mollar_product_card_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement MollarProductCard**

```dart
// lib/core/design_system/molecules/mollar_product_card.dart
import 'package:flutter/material.dart';

class MollarProductCard extends StatelessWidget {
  const MollarProductCard({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.image,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final String price;
  final Widget image;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.surface,
                          width: 4,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: image,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  price,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/molecules/mollar_product_card_test.dart`
Expected: All 3 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/molecules/mollar_product_card.dart test/core/design_system/molecules/mollar_product_card_test.dart
git commit -m "feat(design-system): add MollarProductCard molecule with price badge and ellipsis"
```

---

### Task 6: MollarOrderLineItem (Molecule)

**Files:**
- Create: `lib/core/design_system/molecules/mollar_order_line_item.dart`
- Test: `test/core/design_system/molecules/mollar_order_line_item_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/molecules/mollar_order_line_item_test.dart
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
      await tester.pumpWidget(buildTestable(
        const MollarOrderLineItem(
          title: 'Tapa de Jamón',
          subtitle: 'Cocina • Mesa 04',
          price: '€8.90',
          quantity: 2,
          icon: Icons.restaurant_menu,
        ),
      ));
      expect(find.text('Tapa de Jamón'), findsOneWidget);
      expect(find.text('COCINA • MESA 04'), findsOneWidget);
      expect(find.text('€8.90'), findsOneWidget);
      expect(find.text('x2'), findsOneWidget);
    });

    testWidgets('renders the icon', (tester) async {
      await tester.pumpWidget(buildTestable(
        const MollarOrderLineItem(
          title: 'Item',
          subtitle: 'Sub',
          price: '€1',
          quantity: 1,
          icon: Icons.wine_bar,
        ),
      ));
      expect(find.byIcon(Icons.wine_bar), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestable(
        MollarOrderLineItem(
          title: 'Item',
          subtitle: 'Sub',
          price: '€1',
          quantity: 1,
          icon: Icons.star,
          onTap: () => tapped = true,
        ),
      ));
      await tester.tap(find.text('Item'));
      expect(tapped, isTrue);
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/molecules/mollar_order_line_item_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement MollarOrderLineItem**

```dart
// lib/core/design_system/molecules/mollar_order_line_item.dart
import 'package:flutter/material.dart';

class MollarOrderLineItem extends StatelessWidget {
  const MollarOrderLineItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.quantity,
    required this.icon,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final String price;
  final int quantity;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.primaryFixed.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: colors.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  price,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'x$quantity',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/molecules/mollar_order_line_item_test.dart`
Expected: All 3 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/molecules/mollar_order_line_item.dart test/core/design_system/molecules/mollar_order_line_item_test.dart
git commit -m "feat(design-system): add MollarOrderLineItem molecule with icon and quantity"
```

---

### Task 7: MollarSummaryCard (Organism)

**Files:**
- Create: `lib/core/design_system/organisms/mollar_summary_card.dart`
- Test: `test/core/design_system/organisms/mollar_summary_card_test.dart`

- [ ] **Step 1: Write the failing widget tests**

```dart
// test/core/design_system/organisms/mollar_summary_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/design_system/organisms/mollar_summary_card.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

Widget buildTestable(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  group('MollarSummaryCard', () {
    testWidgets('renders subtotal, tax lines, and total', (tester) async {
      await tester.pumpWidget(buildTestable(
        MollarSummaryCard(
          subtotal: '€19.91',
          taxLines: const [
            (label: 'IVA 21%', amount: '€2.39'),
          ],
          total: '€22.30',
          actionLabel: 'FINALIZAR VENTA',
          onAction: () {},
        ),
      ));
      expect(find.text('€19.91'), findsOneWidget);
      expect(find.text('IVA 21%'), findsOneWidget);
      expect(find.text('€2.39'), findsOneWidget);
      expect(find.text('€22.30'), findsOneWidget);
      expect(find.text('FINALIZAR VENTA'), findsOneWidget);
    });

    testWidgets('renders multiple tax lines', (tester) async {
      await tester.pumpWidget(buildTestable(
        MollarSummaryCard(
          subtotal: '€100.00',
          taxLines: const [
            (label: 'IVA 21%', amount: '€15.00'),
            (label: 'IVA 10%', amount: '€3.00'),
          ],
          total: '€118.00',
          actionLabel: 'COBRAR',
          onAction: () {},
        ),
      ));
      expect(find.text('IVA 21%'), findsOneWidget);
      expect(find.text('€15.00'), findsOneWidget);
      expect(find.text('IVA 10%'), findsOneWidget);
      expect(find.text('€3.00'), findsOneWidget);
    });

    testWidgets('calls onAction when button is tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestable(
        MollarSummaryCard(
          subtotal: '€10',
          taxLines: const [(label: 'IVA', amount: '€2')],
          total: '€12',
          actionLabel: 'PAY',
          onAction: () => tapped = true,
        ),
      ));
      await tester.tap(find.text('PAY'));
      expect(tapped, isTrue);
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/organisms/mollar_summary_card_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement MollarSummaryCard**

```dart
// lib/core/design_system/organisms/mollar_summary_card.dart
import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_button.dart';

typedef TaxLine = ({String label, String amount});

class MollarSummaryCard extends StatelessWidget {
  const MollarSummaryCard({
    required this.subtotal,
    required this.taxLines,
    required this.total,
    required this.actionLabel,
    this.onAction,
    super.key,
  });

  final String subtotal;
  final List<TaxLine> taxLines;
  final String total;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dimWhite = Colors.white.withValues(alpha: 0.8);

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TOTAL A PAGAR',
            style: textTheme.labelSmall?.copyWith(
              color: colors.primaryFixed,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            total,
            style: textTheme.displayMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 32),
          _buildRow('Subtotal', subtotal, dimWhite, textTheme),
          ...taxLines.map(
            (line) => _buildRow(line.label, line.amount, dimWhite, textTheme),
          ),
          const SizedBox(height: 32),
          MollarButton(
            label: actionLabel,
            onPressed: onAction,
            height: 56,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value,
    Color color,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: color),
          ),
          Text(
            value,
            style: textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/core/design_system/organisms/mollar_summary_card_test.dart`
Expected: All 3 tests PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/design_system/organisms/mollar_summary_card.dart test/core/design_system/organisms/mollar_summary_card_test.dart
git commit -m "feat(design-system): add MollarSummaryCard organism with multi-tax-line support"
```

---

### Task 8: Final integration — barrel exports and full test run

**Files:**
- Create: `lib/core/design_system/design_system.dart`

- [ ] **Step 1: Create barrel export file**

```dart
// lib/core/design_system/design_system.dart
/// MollarTPV Design System
///
/// Import this file to access all design system components:
/// ```dart
/// import 'package:mollar_tpv/core/design_system/design_system.dart';
/// ```
library;

// Theme
export 'theme/app_colors.dart';
export 'theme/app_theme.dart';
export 'theme/app_typography.dart';

// Atoms
export 'atoms/mollar_button.dart';
export 'atoms/mollar_currency_field.dart';
export 'atoms/mollar_number_field.dart';
export 'atoms/mollar_search_bar.dart';

// Molecules
export 'molecules/mollar_order_line_item.dart';
export 'molecules/mollar_product_card.dart';

// Organisms
export 'organisms/mollar_summary_card.dart';
```

- [ ] **Step 2: Run all design system tests**

Run: `flutter test test/core/design_system/`
Expected: All 25 tests PASS

- [ ] **Step 3: Run full project analysis**

Run: `dart analyze lib/core/design_system/`
Expected: No issues found

- [ ] **Step 4: Commit**

```bash
git add lib/core/design_system/design_system.dart
git commit -m "feat(design-system): add barrel exports for atomic design system"
```
