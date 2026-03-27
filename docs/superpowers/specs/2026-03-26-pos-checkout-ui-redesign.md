# POS Checkout UI Redesign — Design Spec

**Date:** 2026-03-26
**Branch:** feat/sp7-lan-multi-device-sync (to be continued on a new branch)
**Scope:** `feature_pos` POS screen + `feature_invoice` payment bottom sheet
**Target:** Tablet-first, light theme only, small Spanish retail (café, peluquería, estética, ropa)

---

## Goals

1. Make the POS screen feel like a professional retail POS (Square / SumUp / iZettle style) instead of a generic CRUD app.
2. Fix the information hierarchy in the payment sheet so total and change are unmissable at a glance.
3. Remove all rule violations: no swipe gestures, no forced widths/heights, responsive across phone/tablet/desktop.

## Out of Scope

- Dark theme support
- Phone-specific navigation rework (sidebar collapses to `CategoryChipBar` as a no-change fallback)
- New Bloc events or domain logic
- Verifactu hashing or invoice generation logic

---

## Section 1 — POS Screen Layout

### Layout

`PosPage` becomes a 3-column `Row` with flex weights. No fixed widths anywhere.

| Column | Widget | Flex |
|---|---|---|
| Category Sidebar | `CategorySideRail` | 2 |
| Product Grid | `ProductGrid` | 5 |
| Cart Panel | `CartPanel` | 3 |

Columns are separated by `VerticalDivider` widgets.

On narrow screens (< 600dp) the sidebar is replaced by the existing `CategoryChipBar` stacked above the product grid (same as today — no new code required for this fallback, handled via `LayoutBuilder`).

### Column 1 — `CategorySideRail` (new widget)

**Replaces:** `CategoryChipBar` on tablet/desktop.

Structure:
```
Column
  ├── _SideRailItem("Todos", icon: Icons.apps)          ← always pinned top
  ├── Divider
  ├── Expanded
  │     └── ListView
  │           └── _SideRailItem(category) × N           ← scrollable if overflow
  ├── Divider
  └── _SideRailItem("Sin categoría", icon: Icons.label_off_outlined)  ← always pinned bottom
```

Each `_SideRailItem`:
- `InkWell` wrapping `Padding(all: 12)` → `Row(dot + Text)`
- Color dot: `CircleAvatar(radius: 6, backgroundColor: category.color)`
- Selected state: `Container` with `colorScheme.primaryContainer` background, bold text
- No fixed height — touch target comes entirely from padding
- Full sidebar width (fills `flex: 2` column)

Selection drives the same `ProductBloc` events as `CategoryChipBar` today. The `_selectedCategoryId` state in `PosPage` is unchanged.

### Column 2 — Product Grid

**File:** `product_grid.dart`

Changes:
- `maxCrossAxisExtent`: `160` → `200`
- `childAspectRatio`: `0.85` → `1.0` (square cards)
- Replace thin top color strip (`Container(height: 6)`) with a bold **left border** (`BorderSide(width: 4, color: categoryColor)`) applied via `BoxDecoration` on the card's outer `Material`
- `_BackToCategories` row removed on tablet/desktop (≥ 600dp) — the sidebar always shows the active state. Retained for the phone fallback (< 600dp) where there is no sidebar to navigate back via.

**File:** `category_grid.dart`

- Same `maxCrossAxisExtent` and `childAspectRatio` upgrades as product grid
- `CategoryGrid` is kept for the case where the sidebar is hidden (< 600dp fallback), so no deletion

### Column 3 — Cart Panel

**File:** `cart_panel.dart`

Changes:
- Background: `surfaceContainerLow` → `colorScheme.surface` (plain white)
- `VerticalDivider` on the left edge (provided by `PosPage` layout)
- **Remove `Dismissible`** from `_CartItemRow` entirely. Replace swipe-to-delete with an explicit `IconButton(icon: Icon(Icons.close), onPressed: onDismiss)` on the right side of each row
- `QuantityStepper`: replace the fixed `Container(width: 36, height: 36)` in `_AcceleratingButton` with `InkWell` + `Padding(all: 10)` wrapping the icon — touch target scales with content, no forced size
- Footer pay button: remove `SizedBox(height: 52)` wrapper — the `FilledButton` height is driven purely by `AppTheme.buttonPadding` (already responsive via `screenWidth`)
- "Factura completa" `TextButton` remains unchanged

---

## Section 2 — Payment Bottom Sheet

**Files:** `payment_bottom_sheet.dart`, `payment_numpad.dart`

### Hierarchy Rules (priority order)

1. **Total** — `displayLarge`, centered, `primary` color, full-width header
2. **Change due** — `headlineLarge` in a `primary`-background rounded pill
3. **Method selector** — `SegmentedButton`, secondary prominence
4. **Numpad** — functional, large square keys
5. **Confirm button** — full-width `FilledButton` below change display

### Total Header

Extracted out of `_LeftPanel` into a standalone `_TotalHeader` widget rendered at the very top of both `_SingleColumnLayout` and `_TwoColumnLayout`, spanning full width.

```dart
// Conceptual structure
Column(
  children: [
    Text(l10n.paymentTotal, style: labelLarge, color: onSurfaceVariant),
    Text('€22.53', style: displayLarge, fontWeight: bold, color: primary),
  ]
)
```

### Cash Mode — Change Pill

The current `primaryContainer` box is replaced by a rounded pill:

- Background: `colorScheme.primary`
- Text: `colorScheme.onPrimary`
- Amount: `headlineLarge`, bold
- Label: `labelMedium` above the amount

When `change == 0.0`: pill shows "Exacto ✓" in `surfaceContainerHigh` background + `onSurface` muted text.

When `change < 0` (insufficient): pill is hidden; "Entregado" display shows in `errorContainer`.

### Quick Amount Presets

Added to `PaymentNumpad`: `20 €`, `50 €`, `100 €` preset buttons rendered as a `Wrap` of `OutlinedButton`s **below** the numpad grid (not above, to keep the numpad anchored at top for muscle memory).

New `PaymentNumpad` parameter: `onPreset: ValueChanged<double>?`

The bloc handles this via a new `PaymentEvent.presetPressed(double amount)` event. This keeps preset logic separate from digit-by-digit input and avoids reconstructing a string from a double.

### Numpad Keys

- `childAspectRatio`: `1.8` → `1.4` (more square, easier to tap accurately)
- No other size changes — all sizing remains padding-driven

### Card Mode

Replace the bare `Card` with:

```
Column
  ├── Icon(Icons.contactless, size: 64, color: primary)    ← big terminal icon
  ├── SizedBox(height: 8)
  ├── Text('€22.53', style: displayMedium, bold)
  ├── SizedBox(height: 4)
  ├── Text('Presenta la tarjeta al datáfono', style: bodyMedium, muted)
  ├── SizedBox(height: 24)
  └── FilledButton('Confirmar pago con tarjeta')
```

No new state. Same `PaymentEvent.confirmPressed()` dispatch.

### Split Mode

No structural change. Inherits:
- Full-width `_TotalHeader` at the top
- Remaining amount displayed in the same pill style as cash change (color: `error` when overpaid, `primary` when exact, muted when still due)

### Responsive Behaviour (unchanged)

| Screen width | Presentation |
|---|---|
| < 600dp | `showModalBottomSheet`, single column |
| 600–900dp | `showModalBottomSheet`, two columns |
| > 900dp | `showDialog` centered, two columns |

---

## Files Changed

| File | Change |
|---|---|
| `feature_pos/.../pos_page.dart` | 3-column layout, `LayoutBuilder` for phone fallback |
| `feature_pos/.../category_chip_bar.dart` | Unchanged (used as phone fallback) |
| `feature_pos/.../category_grid.dart` | Larger `maxCrossAxisExtent` + square `childAspectRatio` |
| `feature_pos/.../product_grid.dart` | Larger cards, left-border color stripe, remove `_BackToCategories` |
| `feature_pos/.../cart_panel.dart` | Remove `Dismissible`, add close button, remove `SizedBox(height:52)` |
| `feature_pos/.../quantity_stepper.dart` | Slightly larger touch targets (padding-based) |
| `feature_pos/.../widgets/category_side_rail.dart` | **New file** — `CategorySideRail` + `_SideRailItem` |
| `feature_invoice/.../payment_bottom_sheet.dart` | `_TotalHeader`, change pill, card mode redesign |
| `feature_invoice/.../payment_numpad.dart` | Quick presets (20€/50€/100€), `childAspectRatio: 1.4` |

---

## Rules Checklist

- [ ] No fixed widths or heights (only padding/flex/weights; `VerticalDivider` and `Divider` may have fixed thickness)
- [ ] No swipe gestures (Dismissible removed, replaced with explicit close button)
- [ ] Light theme only (no dark-mode conditionals added)
- [ ] Responsive: phone / tablet / desktop via `LayoutBuilder` and flex weights
- [ ] No new Bloc events except optional `PaymentEvent.presetPressed`
- [ ] No imports across feature boundaries (all changes stay within their feature package)
