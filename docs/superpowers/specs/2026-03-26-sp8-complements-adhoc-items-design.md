# SP8: Complements & Ad-Hoc Items

**Date:** 2026-03-26
**Status:** Approved

## Problem

The POS currently only supports adding catalog products to the cart. Two gaps:

1. **Ad-hoc items** — cashiers need to sell things not in the catalog (one-off services, custom charges) or override the price of an existing product.
2. **Complements/add-ons** — products may have optional extras (oat milk on a coffee, tinte on a haircut) that add to the price.

## Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Complement pricing model | Sub-lines that add to parent price | Standard POS pattern (Square, Toast). Clearer receipts, auditable. |
| Complement organization | Per category | Simple to manage. All products in a category share the same extras. |
| Per-product exclusions | No (KISS) | Cashier just won't tap irrelevant extras. Zero config overhead. |
| Complement selection trigger | Automatic bottom sheet (conditional) | Only appears if category has complements. No hidden gestures. |
| Re-tap product with complements | New cart group (fresh sheet) | Each unit may have different extras. |
| Re-tap product without complements | Increment quantity (existing behavior) | Fast tapping preserved. |
| Cart +/- on group with complements | Increments whole group | Complement qty mirrors parent. Enables "10 of the same" fast. |
| Invoice representation | Separate InvoiceLineItem per complement | Tax clarity, void granularity, Verifactu compliance. |
| Complement IVA type | Inherits parent product's IVA | No separate tax config needed per complement. |

---

## 1. Data Model

### 1.1 Complement Entity (new — `mollar_catalog_domain`)

```dart
Complement {
  id: String
  name: String
  ticketName: String        // abbreviated for receipts
  price: double             // additional PVP (tax-inclusive)
  categoryId: String        // category this complement belongs to
  sortOrder: int            // display order within category
}
```

### 1.2 Complements Drift Table (new — `feature_catalog`)

```sql
complements (
  id            TEXT PRIMARY KEY,
  name          TEXT NOT NULL,
  ticket_name   TEXT NOT NULL,
  price         REAL NOT NULL,
  category_id   TEXT NOT NULL REFERENCES categories(id),
  sort_order    INTEGER NOT NULL DEFAULT 0,
  updated_at    INTEGER NOT NULL,     -- LAN sync
  device_origin TEXT NOT NULL,        -- LAN sync
)
```

### 1.3 CartItem Changes (`feature_pos`)

```dart
CartItem {
  product: Product?              // null for ad-hoc items
  adHocName: String?             // name when ad-hoc
  adHocPrice: double?            // price when ad-hoc
  adHocIvaType: IvaType?         // tax rate when ad-hoc
  quantity: int
  complements: List<Complement>  // selected extras (empty = no extras)
}
```

- `lineTotal` = `(product.pvp + sum(complements.price)) * quantity` (or adHocPrice for ad-hoc)
- `taxAmount` computed from lineTotal using parent's IVA type

### 1.4 InvoiceLineItem Changes (`mollar_invoice_domain`)

```dart
InvoiceLineItem {
  ...existing fields...
  parentLineIndex: int?    // null = normal line, non-null = index of parent line
}
```

At checkout, a CartItem with complements produces N+1 InvoiceLineItems:
- Line 0: parent product (or ad-hoc item)
- Lines 1..N: one per complement, each with `parentLineIndex` pointing to line 0

All complement lines inherit the parent's `ivaType`.

---

## 2. Catalog Management

### 2.1 Category Edit Screen — Complements Subsection

On the category create/edit screen, a new collapsible section "Complementos":

- **List** of existing complements (name, ticket name, price, drag handle for reorder)
- **Add button** → inline row or small dialog: name, ticket name, price fields
- **Edit** → tap to edit inline
- **Delete** → delete button with confirmation

### 2.2 Complement DAO (`feature_catalog`)

New `ComplementDao` with:
- `watchComplementsByCategory(categoryId)` → `Stream<List<Complement>>`
- `getComplementsByCategory(categoryId)` → `Future<List<Complement>>`
- `insertComplement(companion)` / `updateComplement(companion)` / `deleteComplement(id)`

---

## 3. POS Flow

### 3.1 Adding a Catalog Product

```
Tap product card
  ├─ Category has complements?
  │   ├─ YES → Show ComplementSelectionSheet
  │   │         - List of complements (toggle chips or checkboxes, each shows +€price)
  │   │         - "Sin extras" button → adds product bare
  │   │         - "Anadir" button → adds product + selected complements
  │   └─ NO → Add to cart instantly (increment if already exists)
  │
  └─ Product already in cart with complements?
      └─ Always opens fresh ComplementSelectionSheet (new group)
```

### 3.2 Adding an Ad-Hoc Item

- **"Producto libre" card** on the POS grid — always visible, distinct style (e.g., dashed border or icon)
- Tapping opens a **bottom sheet**:
  - Name field (required)
  - Price field (required, numeric)
  - IVA type selector (defaults to business default IVA)
  - "Anadir" button
- Adds a `CartItem` with `product: null` and ad-hoc fields populated

### 3.3 Price Override

- **Edit icon** on cart row (or long-press) → editable price field
- Only affects this cart instance — catalog product untouched
- Original price shown struck through
- Stored as a price override on CartItem, not as ad-hoc

### 3.4 CartItem Price Override Field

```dart
CartItem {
  ...existing fields...
  priceOverride: double?   // if set, replaces product.pvp for this instance
}
```

---

## 4. Cart Panel Display

### 4.1 Cart Row Layout

```
┌───────────────────────────────────────┐
│ Cafe con leche          ×1     €2.00  │
│   ↳ Leche de avena      ×1     €0.30  │
│   ↳ Shot extra          ×1     €0.40  │
├───────────────────────────────────────┤
│ ★ Arreglo especial      ×1     €8.00  │  ← ad-hoc (★ marker)
├───────────────────────────────────────┤
│ Corte de pelo           ×2    €40.00  │
│   ↳ Tinte extra         ×2    €10.00  │  ← qty mirrors parent
├───────────────────────────────────────┤
│ Cafe solo               ×3     €4.50  │  ← no complements, normal row
└───────────────────────────────────────┘
```

### 4.2 Behaviors

- **+/- buttons on parent row** → increments/decrements whole group (parent + complements)
- **Delete parent** → removes parent + all its complements
- **Delete individual complement** → removes just that extra from the group
- **Ad-hoc items** → visually distinct (★ or dashed border), behave like normal cart items
- **Price override** → original price struck through, new price displayed

---

## 5. Checkout & Invoice

At checkout, `CartBloc` converts cart to `InvoiceLineItem` list:

```
CartItem(Cafe con leche, qty=2, complements=[Avena, Shot])
  ↓
InvoiceLineItem(description="Cafe con leche", qty=2, unitPrice=2.00, parentLineIndex=null)  // index 0
InvoiceLineItem(description="Leche de avena", qty=2, unitPrice=0.30, parentLineIndex=0)     // index 1
InvoiceLineItem(description="Shot extra",     qty=2, unitPrice=0.40, parentLineIndex=0)     // index 2
```

- Complement lines inherit parent's `ivaType`
- `TaxBreakdownCalculator` processes all lines (parents + complements) normally
- Verifactu XML includes all lines — complements are standard `<DetalleFactura>` elements
- Receipt printing indents lines where `parentLineIndex != null`

---

## 6. Out of Scope

- Per-product complement exclusions
- Complement quantity independent from parent
- Shared complement groups across multiple categories
- Complement images
- Nested complements (complement of a complement)
