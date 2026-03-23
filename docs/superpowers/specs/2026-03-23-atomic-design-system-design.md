# MollarTPV Atomic Design System

**Date:** 2026-03-23
**Status:** Approved

## Summary

Build 7 reusable Flutter widgets organized using Atomic Design (atoms/molecules/organisms) inside `lib/core/design_system/`. All components derive styling from the existing `AppColors`/`AppTypography` theme tokens extracted from the Stitch UI Kit. Widgets are generic (primitive params, no domain imports).

## Structure

```
lib/core/design_system/
├── theme/           (existing)
├── atoms/
│   ├── mollar_button.dart
│   ├── mollar_search_bar.dart
│   ├── mollar_currency_field.dart
│   └── mollar_number_field.dart
├── molecules/
│   ├── mollar_product_card.dart
│   └── mollar_order_line_item.dart
├── organisms/
│   └── mollar_summary_card.dart
└── templates/       (empty, future page-level layouts)
```

## Atoms

### MollarButton

Thin wrapper enforcing Stitch button styling across the app.

| Param | Type | Notes |
|-------|------|-------|
| `label` | `String` | Button text, displayed uppercase bold |
| `onPressed` | `VoidCallback?` | Null = disabled state (50% opacity) |
| `icon` | `IconData?` | Optional leading Material icon |
| `variant` | `MollarButtonVariant` | `primary`, `tonal`, `outlined` |
| `height` | `double` | Defaults to 48. Summary card uses 56. |

**Styling:**
- Height: configurable (default 48)
- BorderRadius: 12 (rounded-xl)
- `primary` → `secondary` bg, `onSecondary` text (terracotta COBRAR)
- `tonal` → `primaryContainer` bg, `onPrimaryContainer` text
- `outlined` → transparent bg, `outlineVariant` border, `onSurface` text
- Disabled: same bg at 50% opacity, no onTap
- Font: `titleMedium`, w700 (bold, overriding default w600 to match Stitch)

### MollarSearchBar

Search input with leading icon, matching the Stitch "Busqueda Global" pattern.

| Param | Type | Notes |
|-------|------|-------|
| `hint` | `String` | Placeholder text |
| `onChanged` | `ValueChanged<String>?` | Text change callback |
| `controller` | `TextEditingController?` | Optional external controller |

**Styling:**
- Height: 48
- Bg: `surfaceContainerLowest` (white)
- Border: 1px `outlineVariant` at 30% opacity, 2px `primary` on focus
- BorderRadius: 12
- Leading: Material `search` icon in `outline` color
- Font: `bodyMedium`

### MollarCurrencyField

Number input with `€` prefix and optional error validation state.

| Param | Type | Notes |
|-------|------|-------|
| `label` | `String` | Field label (uppercase, tracking-wider) |
| `value` | `String` | Current value |
| `onChanged` | `ValueChanged<String>?` | Value change callback |
| `errorText` | `String?` | If non-null, triggers error state |

**Styling:**
- Height: 48, BorderRadius: 12
- Leading `€` prefix in `outline` color, bold
- Normal: white bg, `outlineVariant` ring
- Error: `errorContainer` bg at 20% opacity, 2px `error` ring, error helper text below
- Font: `titleMedium`, bold

### MollarNumberField

Centered integer input, same structure as currency field without prefix.

| Param | Type | Notes |
|-------|------|-------|
| `label` | `String` | Field label |
| `value` | `String` | Current value |
| `onChanged` | `ValueChanged<String>?` | Value change callback |
| `errorText` | `String?` | If non-null, triggers error state |

**Styling:**
- Same as MollarCurrencyField but text-center, no prefix
- `keyboardType: TextInputType.number`

## Molecules

### MollarProductCard

Tappable product card with image area, title, subtitle, and price badge.

| Param | Type | Notes |
|-------|------|-------|
| `title` | `String` | Product name |
| `subtitle` | `String` | Category, size, etc. |
| `price` | `String` | Formatted price string (e.g. "12.50€") |
| `image` | `Widget` | Flexible image widget (Icon, Image, etc.) |
| `onTap` | `VoidCallback?` | Tap handler |

**Styling:**
- Bg: `surfaceContainerLowest`, BorderRadius: 12
- Image area: aspect-square, `surfaceContainer` bg, rounded, 4px surface border
- Price badge: top-right absolute, `secondary` bg, white text, bold, pill-shaped
- Hover/press: border transitions to `primaryFixed`
- Title: `titleSmall`, bold, maxLines: 1, ellipsis. Subtitle: `bodySmall`, `onSurfaceVariant`, maxLines: 1, ellipsis
- Note: Stitch HTML uses `rounded-full` for artistic effect; production uses rectangular rounded-xl

### MollarOrderLineItem

Single row in an order list with icon, details, and price/quantity.

| Param | Type | Notes |
|-------|------|-------|
| `title` | `String` | Item name |
| `subtitle` | `String` | Category, table, etc. |
| `price` | `String` | Formatted price |
| `quantity` | `int` | Item count |
| `icon` | `IconData` | Leading icon |
| `onTap` | `VoidCallback?` | Optional tap handler |

**Styling:**
- Padding: 16, bottom border `surfaceContainer`
- Leading: 48x48 rounded-lg container, `primaryFixed` bg at 20% opacity, `primary` icon
- Title: `bodyMedium`, bold. Subtitle: `labelSmall`, `onSurfaceVariant`, uppercase tracking-widest
- Trailing: price `bodyMedium` bold, quantity `labelSmall` `secondary` bold ("x2")

## Organisms

### MollarSummaryCard

Dark summary card showing totals breakdown and action button.

| Param | Type | Notes |
|-------|------|-------|
| `subtotal` | `String` | Formatted subtotal |
| `taxLines` | `List<({String label, String amount})>` | e.g. [("IVA 21%", "€2.39"), ("IVA 10%", "€0.50")]. Supports mixed rates for Veri*factu. |
| `total` | `String` | Formatted grand total |
| `actionLabel` | `String` | Button text (e.g. "FINALIZAR VENTA") |
| `onAction` | `VoidCallback?` | Action callback |

**Styling:**
- Bg: `primary` (dark green), BorderRadius: 12, padding: 32
- "Total a Pagar" label: `labelSmall`, `primaryFixed` color, uppercase tracking-widest
- Total value: `displayMedium`, bold, white
- Breakdown rows: `bodySmall`, white at 80% opacity
- Action button: full-width MollarButton `primary` variant (secondary bg)

## Design Decisions

1. **Generic params over domain types** — widgets take `String`/`Widget`/`VoidCallback`, not `Product` or `InvoiceLine`. Feature layers map domain → widget params.
2. **Theme.of(context) over hardcoded colors** — all colors/fonts come from the theme, making dark mode support trivial later.
3. **No custom switch/checkbox/radio/bottom-nav** — Material 3 defaults + our ColorScheme handle these correctly already. KISS.
4. **Atomic Design hierarchy** — atoms (single-purpose inputs/buttons), molecules (composed cards), organisms (full sections). Templates reserved for future page layouts.
