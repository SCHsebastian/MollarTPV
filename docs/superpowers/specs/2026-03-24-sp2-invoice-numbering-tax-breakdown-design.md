# SP2 — Invoice Numbering, Tax Breakdown & Invoice Types

**Date:** 2026-03-24
**Status:** Approved
**Sprint:** 2
**Parent spec:** `docs/superpowers/specs/2026-03-23-verifactu-compliance-design.md` (SP2 section)

---

## 1. Context & Goal

Sprint 1 delivered the Melos monorepo, five working features (POS, Catalog, Clients, Invoices, Settings), and a design system. The checkout flow currently creates a bare invoice with line items and a total — no invoice type, no numbering, no tax breakdown.

SP2 makes invoices Verifactu-aware by adding:
- **Invoice Types (F1/F2)** — completa vs simplificada, with a 3,000€ domain rule
- **Invoice Numbering** — series prefix + atomic sequential counter per device
- **Tax Breakdown (Desglose)** — baseImponible/cuotaIva per IVA rate group, stored canonically

No schema migrations — no production clients exist. Tables are redefined directly.

---

## 2. Key Decisions

| Decision | Choice | Rationale |
|---|---|---|
| F1/F2 default | Default F2, force/allow F1 upgrade | 95%+ of sales are F2 tickets. Minimal friction. |
| Client picker | Route-based (`/clients/select` via go_router pop result) | Respects feature isolation. Reusable for SP5 rectificativas and future flows. |
| Tax calculation location | Pure domain service `TaxBreakdownCalculator` in `mollar_invoice_domain` | Legally critical math deserves isolation and exhaustive tests. Reusable in SP5. |
| 3,000€ threshold enforcement | Domain layer (use case rejects F2 > 3,000€) | Legal business rule, not UI logic. CartBloc also checks preemptively for UX. |
| Prices | Tax-inclusive (PVP). Already stored this way on Product. | Spanish retail standard. Desglose extracts net from gross. |
| Rounding | Banker's rounding, per tax-rate group (not per line) | Financial standard. Minimizes floating-point drift. |
| Schema migrations | None — redefine tables, reset schema version | No production data to migrate. |

---

## 3. Data Model

### 3.1 Updated Invoice Entity (`mollar_invoice_domain`)

```
Invoice:
  id: String                        // UUID (existing)
  seriesPrefix: String              // NEW — device series letter (e.g., "A")
  sequentialNumber: int             // NEW — auto-incremented, never reused
  invoiceType: InvoiceType          // NEW — F1 or F2
  clientId: String?                 // NEW — FK to Client, required for F1
  lineItems: List<InvoiceLineItem>  // existing, unchanged
  taxBreakdowns: List<TaxBreakdown> // NEW — computed desglose per IVA rate
  totalAmount: double               // NEW — canonical total, stored at issuance
  totalTax: double                  // NEW — canonical total tax, stored at issuance
  issuedAt: DateTime                // existing
  generatedAt: DateTime             // NEW — with timezone, for hash (FechaHoraHusoGenRegistro in SP3)
  status: InvoiceStatus             // existing (remove 'draft')

  // Derived (not stored):
  displayNumber: String             // e.g., "AF2-000001"
```

**InvoiceStatus:** `issued`, `paid`, `annulled`, `corrected` — `draft` removed. The cart is the draft. `annulled` and `corrected` are unused until SP5 but align with the master spec's Verifactu semantics now to avoid schema churn later.

### 3.2 InvoiceType Enum (`mollar_core`)

```dart
enum InvoiceType { f1, f2 }
```

Placed in `mollar_core` alongside `IvaType` — shared across features.

### 3.3 TaxBreakdown Entity (`mollar_invoice_domain`)

```
TaxBreakdown:
  ivaType: IvaType                  // general, reducido, superreducido, exento
  tipoImpositivo: double            // 21.0, 10.0, 4.0, 0.0
  baseImponible: double             // net amount for this rate group
  cuotaIva: double                  // tax amount for this rate group
```

Freezed value object. One per IVA rate per invoice.

### 3.4 InvoiceLineItem (unchanged)

```
InvoiceLineItem:
  description: String
  quantity: int
  unitPrice: double                 // tax-inclusive (PVP)
  ivaType: IvaType
  productId: String?
```

---

## 4. TaxBreakdownCalculator

Pure domain service. Location: `core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart`

**Input:** `List<InvoiceLineItem>`

**Algorithm:**
1. Group line items by `ivaType`
2. Per group:
   - `groupTotal = Σ(unitPrice × quantity)` — sum of tax-inclusive line totals
   - `baseImponible = groupTotal / (1 + rate/100)` — banker's rounding to 2 decimals
   - `cuotaIva = groupTotal - baseImponible` — banker's rounding to 2 decimals
3. Output: `List<TaxBreakdown>` + `totalAmount` (Σ groupTotal) + `totalTax` (Σ cuotaIva)

**Why per-group, not per-line?** Rounding per line and summing introduces more floating-point drift than rounding the group aggregate. The master spec prescribes this approach.

**Banker's rounding:** Dart's `double.roundToDouble()` rounds half-away-from-zero (IEEE 754), not half-to-even. A custom rounding helper is needed:

```dart
double bankersRound(double value, int decimals) {
  final factor = pow(10, decimals);
  final shifted = value * factor;
  final truncated = shifted.truncateToDouble();
  final remainder = (shifted - truncated).abs();
  if (remainder == 0.5) {
    // Round to even
    return (truncated.isEven ? truncated : truncated + (shifted >= 0 ? 1 : -1)) / factor;
  }
  return shifted.roundToDouble() / factor;
}
```

---

## 5. Invoice Numbering

### 5.1 Counter Table

```
InvoiceCounters:
  seriesPrefix   TEXT (PK)     // e.g., "A"
  lastNumber     INTEGER       // starts at 0
```

### 5.2 Numbering Flow

Inside the same Drift transaction as invoice insertion:
1. Read `BusinessConfig.invoiceSeriesPrefix`
2. `SELECT last_number FROM invoice_counters WHERE series_prefix = ?`
3. If no row → insert with `last_number = 0` (first invoice for this device)
4. `newNumber = lastNumber + 1`
5. `UPDATE invoice_counters SET last_number = newNumber`
6. Assign `newNumber` as the invoice's `sequentialNumber`

Sequential numbers are never reused, even after annulment (SP5).

### 5.3 Display Format

`{prefix}{type}-{number:06d}` → e.g., `AF2-000001`

Derived getter on Invoice entity. Not stored — the raw components (`seriesPrefix`, `sequentialNumber`, `invoiceType`) are stored separately for XML/hash usage.

---

## 6. Checkout Flow

### 6.1 Current Flow

Cart → Pay → `IssueInvoiceUseCase(lineItems)` → Invoice created.

### 6.2 New Flow

1. User taps **"Cobrar"** in CartPanel
2. CartBloc checks `total > 3000` preemptively (UX convenience):
   - **> 3,000€:** Navigate to `/clients/select`, receive `Client?` back. Issue as F1.
   - **≤ 3,000€:** Default F2. Issue immediately.
3. User can voluntarily request F1 via a secondary "Factura completa" button → navigates to `/clients/select`.
4. Client selected → issue as F1 with `clientId`.
5. Client selection cancelled → return to cart. If total > 3,000€, checkout is blocked — the sale cannot proceed without a client (F2 is not allowed). The UI should make this clear.

### 6.3 Domain Validation

`IssueInvoiceUseCase` enforces:
- If `invoiceType == F2` and `totalAmount > 3000` → return `F1RequiredFailure`
- If `invoiceType == F1` and `clientId == null` → return `ClientRequiredFailure`

The domain is the safety net. The CartBloc checks preemptively for UX, but the use case rejects invalid combinations regardless.

### 6.4 CartBloc Changes

**New events:**
- `CartFacturaCompletaPressed` — user wants F1
- `CartClientSelected(Client client)` — returned from picker
- `CartClientSelectionCancelled` — user backed out of picker

**Updated event:**
- `CartCheckoutPressed` — now carries optional `invoiceType` and `clientId`

### 6.5 IssueInvoiceUseCase Changes

**Updated params:**
```
IssueInvoiceParams:
  lineItems: List<InvoiceLineItem>
  invoiceType: InvoiceType
  clientId: String?
```

The `seriesPrefix` is **not** passed by the caller. The use case reads it from `BusinessConfigRepository` internally — the CartBloc should not need to know about series prefixes.

**Inside the use case:**
1. Validate domain rules (F2 ≤ 3,000€, F1 requires clientId)
2. Call `TaxBreakdownCalculator` → get breakdowns, totalAmount, totalTax
3. Delegate to repository with all data

**Repository:**
1. Get next sequential number (atomic, in transaction)
2. Build Invoice entity
3. Persist invoice + line items + tax breakdowns in same transaction
4. Return `Either<Failure, Invoice>`

### 6.6 Client Picker Route

New route `/clients/select` in `feature_client`:
- Reuses `ClientListPage` in "picker mode" (tap returns client via `context.pop(client)`)
- `feature_pos` navigates via `go_router` and reads the result — no direct import
- Same pattern as Android's `setFragmentResult` / `Navigation Component` result

---

## 7. Drift Schema

No migrations. Tables redefined directly. Schema version reset.

### 7.1 Updated Tables (`feature_invoice`)

```sql
-- Invoices (updated)
invoices:
  id              TEXT PRIMARY KEY
  series_prefix   TEXT NOT NULL
  sequential_number INTEGER NOT NULL
  invoice_type    TEXT NOT NULL          -- "f1" or "f2"
  client_id       TEXT                   -- nullable, FK conceptual
  total_amount    REAL NOT NULL
  total_tax       REAL NOT NULL
  issued_at       DATETIME NOT NULL
  generated_at    DATETIME NOT NULL      -- with timezone, for SP3 hash
  status          TEXT NOT NULL          -- "issued", "paid", "annulled", "corrected"

-- InvoiceLineItems (unchanged)
invoice_line_items:
  id              INTEGER PRIMARY KEY AUTOINCREMENT
  invoice_id      TEXT NOT NULL REFERENCES invoices(id)
  description     TEXT NOT NULL
  quantity        INTEGER NOT NULL
  unit_price      REAL NOT NULL
  iva_type        TEXT NOT NULL
  product_id      TEXT

-- InvoiceTaxBreakdowns (NEW)
invoice_tax_breakdowns:
  id              INTEGER PRIMARY KEY AUTOINCREMENT
  invoice_id      TEXT NOT NULL REFERENCES invoices(id)
  iva_type        TEXT NOT NULL
  tipo_impositivo REAL NOT NULL
  base_imponible  REAL NOT NULL
  cuota_iva       REAL NOT NULL

-- InvoiceCounters (NEW)
invoice_counters:
  series_prefix   TEXT PRIMARY KEY
  last_number     INTEGER NOT NULL
```

### 7.2 DAO Updates

`InvoiceDao`:
- `insertInvoiceWithItemsAndBreakdowns()` — single transaction: insert invoice + line items + breakdowns + increment counter
- `getInvoiceWithDetails(id)` — joins invoice + line items + breakdowns
- Updated list queries to include new fields

### 7.3 AppDatabase

- Register new tables (`InvoiceTaxBreakdowns`, `InvoiceCounters`)
- Reset schema version (no migration strategy needed)

---

## 8. Invoice Detail & List UI

### 8.1 Invoice Detail Page (`feature_invoice`)

Currently a skeleton. Now displays:
- Invoice display number (`AF2-000001`)
- Invoice type badge (F1/F2)
- Client info section (visible only for F1)
- Line items list (existing)
- Tax breakdown table: per IVA rate showing baseImponible, cuotaIva, tipoImpositivo
- Totals: total base, total tax, total amount
- Status and date (existing)

### 8.2 Invoice List Page

- Display `displayNumber` instead of raw ID
- Show invoice type as chip/badge
- No structural changes

---

## 9. Package Dependency Map

```
mollar_core
  └── + InvoiceType enum

mollar_invoice_domain
  └── + TaxBreakdown entity
  └── + TaxBreakdownCalculator service
  └── ~ Updated Invoice entity (new fields)
  └── ~ Updated IssueInvoiceUseCase (richer params, domain validation)

feature_invoice
  └── ~ Updated Drift tables (no migration)
  └── ~ Updated DAO (breakdowns + counter)
  └── ~ Updated Repository (orchestrates calculator + numbering)
  └── ~ Updated InvoiceDetailPage (desglose, type, number)
  └── ~ Updated InvoiceListPage (display number, type badge)

feature_client
  └── + /clients/select route (picker mode, returns Client via pop)

feature_pos
  └── ~ Updated CartBloc (F1/F2 flow, client picker navigation)
  └── ~ Updated CartPanel ("Factura completa" button)

app
  └── ~ Updated AppDatabase (new tables registered)
  └── ~ Updated router (/clients/select route)
  └── ~ Schema version reset
```

**Dependency flow:**
- `feature_pos` → `mollar_core` (InvoiceType), `mollar_invoice_domain` (use case) ✅
- `feature_pos` → `feature_client` — **NEVER**. Route navigation only ✅
- `feature_invoice` → `mollar_invoice_domain` ✅
- `feature_client` → `mollar_client_domain` ✅

No new cross-feature imports.

---

## 10. Implementation Approach

**Bottom-up (Data → Domain → Presentation):**

1. **Data model & schema** — Drift tables, InvoiceType enum, TaxBreakdown entity, updated Invoice entity
2. **Domain services** — TaxBreakdownCalculator with exhaustive tests
3. **Use cases** — Updated IssueInvoiceUseCase with domain validation
4. **Data layer** — DAO, Repository, counter logic
5. **Client picker route** — `/clients/select` in feature_client
6. **POS checkout flow** — CartBloc updates, CartPanel UI
7. **Invoice display** — Detail page desglose, list page number/type
8. **Integration** — AppDatabase, router, DI wiring
