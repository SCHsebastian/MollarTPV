# Widget Previews for Presentation Modules

**Date:** 2026-03-22
**Status:** Approved

## Goal

Add Flutter Widget Previews (`@Preview` annotation) to the presentation layer, enabling real-time visual iteration on widgets in isolation — similar to Jetpack Compose's `@Preview`.

## Scope

- Extract inline private widget methods from `IssueInvoicePage` into standalone public widgets
- Create a reusable `AppPreview` custom annotation that applies `AppTheme` in both light and dark modes
- Add colocated `*_preview.dart` files for each previewable widget and page
- Convention: all future previewable widgets across all features should follow the `<widget>_preview.dart` colocated file pattern

## Flutter Widget Previews

- Requires Flutter 3.35+ (project uses 3.38+, so we're good)
- `@Preview` annotation from `package:flutter/widget_previews.dart`
- Can be applied to top-level functions returning `Widget` with no required arguments
- Run via `flutter widget-preview start` or IDE integration (Flutter 3.38+)

## File Structure

```
lib/
├── core/design_system/previews/
│   └── app_preview.dart                          ← custom MultiPreview annotation
├── features/feature_invoice/presentation/
│   ├── widgets/
│   │   ├── line_item_input.dart                  ← extracted widget
│   │   ├── line_item_input_preview.dart           ← preview
│   │   ├── line_items_list.dart                  ← extracted widget
│   │   └── line_items_list_preview.dart           ← preview
│   └── pages/
│       ├── issue_invoice_page.dart                ← refactored to use extracted widgets
│       └── issue_invoice_page_preview.dart         ← preview with fake use case
```

## Component Details

### 1. `AppPreview` (custom annotation)

**File:** `lib/core/design_system/previews/app_preview.dart`

Extends `MultiPreview` to generate light + dark previews with `AppTheme` applied. Every preview file uses `@AppPreview()` instead of raw `@Preview`.

```dart
import 'package:flutter/widget_previews.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

final class AppPreview extends MultiPreview {
  const AppPreview();

  @override
  List<Preview> get previews => const [
    Preview(
      group: 'Theme',
      name: 'Light',
      brightness: Brightness.light,
      theme: _themeBuilder,
    ),
    Preview(
      group: 'Theme',
      name: 'Dark',
      brightness: Brightness.dark,
      theme: _themeBuilder,
    ),
  ];

  static PreviewThemeData _themeBuilder() {
    return PreviewThemeData(
      materialLight: AppTheme.light,
      materialDark: AppTheme.dark,
    );
  }
}
```

### 2. `LineItemInput` (extracted widget)

**File:** `lib/features/feature_invoice/presentation/widgets/line_item_input.dart`

A `StatefulWidget` that owns its own `TextEditingController`s for description, quantity, and price fields. Exposes a single callback:

```dart
typedef OnLineItemAdded = void Function(String description, int quantity, double price);

class LineItemInput extends StatefulWidget {
  const LineItemInput({super.key, required this.onAdd});
  final OnLineItemAdded onAdd;
}
```

**Behavior:** Validates inputs (non-empty description, quantity > 0, price > 0), calls `onAdd`, then clears fields. Same logic currently in `_IssueInvoicePageState._addLineItem()`.

### 3. `LineItemsList` (extracted widget)

**File:** `lib/features/feature_invoice/presentation/widgets/line_items_list.dart`

A pure `StatelessWidget` that renders a `Card` with `ListTile`s:

```dart
class LineItemsList extends StatelessWidget {
  const LineItemsList({super.key, required this.items});
  final List<InvoiceLineItem> items;
}
```

Renders the same Card + ListTile layout currently in `_IssueInvoicePageState._buildLineItemsList()`. Obtains theme via `Theme.of(context)` internally (the Flutter-idiomatic way) rather than receiving `ThemeData` as a constructor parameter.

### 4. `IssueInvoicePage` (refactored)

The page drops its `_descriptionCtrl`, `_quantityCtrl`, `_priceCtrl` (now owned by `LineItemInput`) and replaces private builder methods with the new widgets:

```dart
LineItemInput(onAdd: (desc, qty, price) {
  setState(() {
    _lineItems.add(InvoiceLineItem(description: desc, quantity: qty, unitPrice: price));
  });
}),
if (_lineItems.isNotEmpty) LineItemsList(items: _lineItems),
```

Page retains: `_formKey`, `_customerNameCtrl`, `_lineItems` list, BLoC interaction. The "Line Items" `Text` header and its spacing remain in the page, not inside the extracted widgets. The `dispose()` method is updated to only dispose `_customerNameCtrl` (the three removed controllers are now managed by `LineItemInput`).

### 5. Preview Files

**`line_item_input_preview.dart`:**
```dart
@AppPreview()
Widget lineItemInputPreview() => LineItemInput(onAdd: (_, __, ___) {});
```

**`line_items_list_preview.dart`:**
```dart
@AppPreview()
Widget lineItemsListPreview() => LineItemsList(
  items: [
    InvoiceLineItem(description: 'Haircut', quantity: 1, unitPrice: 15.0),
    InvoiceLineItem(description: 'Hair coloring', quantity: 1, unitPrice: 35.0),
    InvoiceLineItem(description: 'Beard trim', quantity: 2, unitPrice: 8.0),
  ],
);
```

**`issue_invoice_page_preview.dart`:**

Uses a `_FakeIssueInvoiceUseCase` defined in the preview file that returns a canned `Right(Invoice(...))`. This keeps test dependencies out of `lib/`.

```dart
class _FakeIssueInvoiceUseCase extends IssueInvoiceUseCase {
  _FakeIssueInvoiceUseCase() : super(_FakeInvoiceRepository());
}

class _FakeInvoiceRepository implements InvoiceRepository {
  @override
  Future<Either<Failure, Invoice>> issueInvoice({
    required String customerName,
    required List<InvoiceLineItem> lineItems,
  }) async {
    return Right(Invoice(
      id: 'preview-001',
      customerName: customerName,
      lineItems: lineItems,
      issuedAt: DateTime.now(),
      status: InvoiceStatus.issued,
    ));
  }
}

@AppPreview()
Widget issueInvoicePagePreview() {
  return BlocProvider(
    create: (_) => InvoiceBloc(issueInvoiceUseCase: _FakeIssueInvoiceUseCase()),
    child: const IssueInvoicePage(),
  );
}
```

## What Changes in Existing Code

| File | Change |
|------|--------|
| `issue_invoice_page.dart` | Remove 3 TextEditingControllers, replace `_buildLineItemInput()` and `_buildLineItemsList()` with `LineItemInput` and `LineItemsList` widgets |
| No other existing files are modified | |

## Known Issue

`AppTheme.light` does not explicitly set `useMaterial3: true` while `AppTheme.dark` does. This is a pre-existing inconsistency. Previews will surface this visually — consider fixing it as a follow-up.

## What Does NOT Change

- BLoC, Events, States — untouched
- Domain layer — untouched
- Data layer — untouched
- Routing — untouched
- DI registration — untouched
- `AppTheme` — untouched (only imported by `AppPreview`)

## How to Run

```shell
flutter widget-preview start
```

Or use VS Code / IDE integration (Flutter 3.38+ required).
