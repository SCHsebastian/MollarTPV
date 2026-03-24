# SP5: Payments, Invoice Annulation & Rectificativa

## Overview

SP5 adds three capabilities to Mollar TPV:

1. **Payment Processing** — Cash, card, and split payments with tender/change calculation
2. **Invoice Annulation (Void)** — Cancel issued invoices with AEAT-compliant anulación hash chain record
3. **Factura Rectificativa** — Corrective invoices (por sustitución and por diferencias) with R1/R5 types

All changes live within existing packages (`mollar_core`, `mollar_invoice_domain`, `feature_invoice`, `feature_pos`). No new packages are created.

---

## Scope

### In Scope
- Payment method selection: cash, card, split (multiple methods per invoice)
- Tender amount entry with numpad and quick-amount buttons
- Change calculation for cash payments
- Adaptive bottom sheet for payment (phone/tablet/desktop)
- Invoice void with anulación hash chain record
- Rectificativa por sustitución (full replacement) and por diferencias (adjustment only)
- R1 (general errors) and R5 (simplified invoice correction) types
- Void and Rectify buttons on invoice detail page
- 3-step rectificativa wizard (choose method → edit items → confirm)
- Domain validation: R5 inherits F2's 3,000€ limit

### Out of Scope
- Card terminal hardware integration (card = manual confirmation by cashier)
- R2 (bankruptcy), R3 (uncollectable debts), R4 (other) rectificativa types
- Drift schema migrations (destructive DB recreation during development)
- Barcode/NFC payment methods
- Refund payment flows separate from rectificativa

---

## Domain Model Changes

### New Enums in `mollar_core`

```dart
enum PaymentMethod { cash, card }

enum CorrectionMethod { sustitution, diferencias }
```

### InvoiceType Expansion in `mollar_core`

```dart
enum InvoiceType { f1, f2, r1, r5 }
```

Single enum matching AEAT's `TipoFactura` field. R-types require additional metadata on the Invoice entity, enforced via `@Assert`.

### New Value Object in `mollar_invoice_domain`

```dart
@freezed
abstract class PaymentEntry with _$PaymentEntry {
  const factory PaymentEntry({
    required PaymentMethod method,
    required double amount,
  }) = _PaymentEntry;
}
```

### Invoice Entity Changes

New fields added to the existing `Invoice` freezed class:

```dart
@freezed
abstract class Invoice with _$Invoice {
  @Assert(
    '(invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5) '
    '? (rectifiedInvoiceId != null && correctionMethod != null) '
    ': (rectifiedInvoiceId == null && correctionMethod == null)',
    'R-type invoices require rectifiedInvoiceId and correctionMethod; F-types must not have them',
  )
  const factory Invoice({
    required String id,
    required String seriesPrefix,
    required int sequentialNumber,
    required InvoiceType invoiceType,
    required List<InvoiceLineItem> lineItems,
    required List<TaxBreakdown> taxBreakdowns,
    required List<PaymentEntry> payments,         // NEW
    required double totalAmount,
    required double totalTax,
    required DateTime issuedAt,
    required DateTime generatedAt,
    required InvoiceStatus status,
    String? clientId,
    String? currentHash,
    String? previousHash,
    String? rectifiedInvoiceId,                   // NEW
    CorrectionMethod? correctionMethod,           // NEW
  }) = _Invoice;
}
```

### New Drift Table

```dart
@DataClassName('PaymentRecord')
class InvoicePayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get method => text()();   // "cash" or "card"
  RealColumn get amount => real()();
}
```

### Invoices Table Additions

Two new nullable columns on the existing `Invoices` Drift table:

```dart
TextColumn get rectifiedInvoiceId => text().nullable()();
TextColumn get correctionMethod => text().nullable()();
```

Schema version bumped, no migration written (destructive recreation during dev).

---

## Use Cases

### ProcessSaleUseCase (new)

Atomic "sell and invoice" operation. Composes `IssueInvoiceUseCase`.

**Input:**
```dart
class ProcessSaleParams {
  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;        // f1 or f2
  final List<PaymentEntry> payments;
  final String? clientId;
}
```

**Output:** `Either<Failure, SaleResult>`
```dart
class SaleResult {
  final Invoice invoice;
  final double change;
}
```

**Flow:**
1. Validate `sum(payments.amount) >= totalAmount`
2. Validate only cash can produce change (card must be exact or part of split)
3. Compute change = cash tendered - (totalAmount - card amount)
4. Delegate to `IssueInvoiceUseCase` with status = `paid`
5. Store `PaymentEntry` records in same Drift transaction
6. Return `SaleResult` with invoice and change amount

**Validation rules:**
- Total payments must cover invoice total
- Card payments cannot exceed their share (no change from card)
- F1/F2 validations still apply (3,000€ limit, client for F1)

### VoidInvoiceUseCase (new)

Voids an invoice and creates an anulación hash chain record.

**Input:**
```dart
class VoidInvoiceParams {
  final String invoiceId;
}
```

**Output:** `Either<Failure, VoidResult>`
```dart
class VoidResult {
  final Invoice voidedInvoice;
  final String anulacionHash;
}
```

**Flow:**
1. Fetch original invoice — fail if not found
2. Validate status is `paid` (cannot void annulled/corrected invoices)
3. Fetch BusinessConfig for NIF
4. Clock manipulation guard (reject if `now < lastInvoiceTimestamp`)
5. Compute `generatedAt` ISO 8601 string (single source of truth)
6. Atomic Drift transaction:
   a. Get last hash for the series
   b. Compute anulación hash via `InvoiceHashService.computeAnulacionHash()`
   c. Insert hash record (references original invoice, type = anulación)
   d. Update original invoice status → `annulled`
7. Return `VoidResult`

**Key:** No new invoice is created. Anulación is a hash chain record only.

### IssueRectificativaUseCase (new)

Issues a corrective invoice that supersedes a previous one.

**Input:**
```dart
class IssueRectificativaParams {
  final String originalInvoiceId;
  final CorrectionMethod correctionMethod;
  final List<InvoiceLineItem> lineItems;
  final List<PaymentEntry> payments;
  final String? clientId;
}
```

**Output:** `Either<Failure, RectificativaResult>`
```dart
class RectificativaResult {
  final Invoice rectificativa;
  final Invoice originalInvoice;    // with updated status
}
```

**Flow:**
1. Fetch original invoice — fail if not found
2. Validate status is `paid` (cannot rectify annulled/corrected)
3. Determine rectificativa type automatically:
   - Original was F2 → R5
   - Original was F1 → R1
4. Derive series prefix: `"R" + original.seriesPrefix` (e.g., "A" → "RA")
5. Validate correction method rules:
   - Diferencias: `totalAmount` can be negative (refund) or positive (surcharge)
   - Sustitución: `totalAmount` must be positive (full replacement)
6. If R5 + sustitución + total > 3,000€:
   - Return `RectificativaExceedsSimplifiedLimit` failure
   - UI catches this and prompts for client data to upgrade to R1
7. If R1: validate `clientId` is present
8. Compute tax breakdowns via `TaxBreakdownCalculator`
9. Atomic Drift transaction:
   a. Get next sequential number for "RA" series
   b. Compute alta hash via `InvoiceHashService.computeAltaHash()` (it IS a new invoice)
   c. Insert rectificativa invoice (type R1/R5, correctionMethod, rectifiedInvoiceId)
   d. Insert line items, tax breakdowns, payments, hash record
   e. Update original invoice status → `corrected`
10. Return `RectificativaResult`

**Negative quantities:** For diferencias, line items use negative `quantity` values (e.g., `quantity: -1, unitPrice: 15.0` = -15€ refund). `unitPrice` stays positive — the sign is on the quantity. `InvoiceLineItem.totalPrice` will naturally return negative values (`-1 * 15.0 = -15.0`). `TaxBreakdownCalculator` must handle negative `baseImponible` and `cuotaIva` — the existing `quantity * unitPrice` grouping logic works correctly with negatives, but any assertions or guards assuming positive values must be removed for diferencias line items.

---

## UI Design

### Payment Bottom Sheet (POS Checkout)

**Trigger:** User taps "Pay" on cart.

**Layout adaptation:**
- **Phone:** Full-height bottom sheet, single column. Method tabs at top, numpad below.
- **Tablet:** Bottom sheet with two columns — left: method tabs + payment summary + confirm; right: numpad + quick amounts.
- **Desktop:** Centered modal dialog with same two-column layout as tablet.

**Three modes:**

1. **Cash:** Numpad for tender amount. Quick buttons: 50€, 100€, Exact. Change calculated and shown on confirm button.
2. **Card:** Simple confirm button. Amount = invoice total (or remaining in split). No numpad needed — cashier confirms their terminal approved.
3. **Split:** List of added payment entries. Tap entry to edit amount via numpad. "Add payment method" button. "Rest" quick button auto-fills remaining amount. Confirm enabled when `remaining = 0`. Each entry has a remove (✕) button.

**BLoC:** `PaymentBloc` in `feature_invoice`:
- Events: `PaymentMethodSelected`, `AmountEntered`, `QuickAmountPressed`, `SplitEntryAdded`, `SplitEntryRemoved`, `PaymentConfirmed`
- States: `PaymentState { selectedMethod, entries: List<PaymentEntry>, tenderedAmount, total, remaining, change }`

### Invoice Detail — Void & Rectify Buttons

Two new action buttons on the existing invoice detail page, below the QR/hash section:

- **"Void Invoice"** (red) — visible only when status = `paid`
- **"Rectify"** (amber) — visible only when status = `paid`

Both buttons show a confirmation dialog before proceeding.

**Status-dependent display:**
- **Paid:** Both buttons active. Payment info section shown (method + amounts + change).
- **Annulled:** Both buttons disabled/hidden. Strikethrough on line items. Red banner: "Invoice voided" + anulación hash.
- **Corrected:** Both buttons disabled/hidden. Amber banner: "Corrected by rectificativa" + link to the rectificativa invoice.

### Rectificativa Creation Flow

3-step wizard, presented as a full-screen page (not a bottom sheet — too much content for an overlay).

**Step 1 — Choose Method:**
- Two tappable cards: "Por Sustitución" and "Por Diferencias"
- Brief description on each card
- Shows original invoice reference and amount
- "Continue" button

**Step 2a — Sustitución (Edit Items):**
- Pre-populated with original invoice's line items
- User can edit quantities, prices, add/remove items
- Shows new total in real-time
- "Continue to Payment" button

**Step 2b — Diferencias (Enter Adjustment):**
- Simple form: description + amount (with +/- toggle or negative numpad)
- Shows whether this is a refund or surcharge
- "Continue to Payment" button

**Step 3 — Confirm:**
- Summary: type (R1/R5), method (S/I), original reference, series prefix, amount
- Payment section (reuses payment bottom sheet or inline payment)
- "Issue Rectificativa" button

**Layout adaptation:**
- **Phone:** Stacked single-column wizard
- **Tablet/Desktop:** Two-column where applicable (e.g., item list + summary side by side)

---

## Data Layer Changes

### InvoiceDao Extensions

**Modified:**
- `insertInvoiceWithDetails()` — add `List<PaymentRecord>` parameter, insert payment records in same transaction

**New methods:**
- `insertAnulacionHashRecord(...)` — insert hash record for void operation + update invoice status atomically
- `getPaymentsForInvoice(String invoiceId)` — fetch payment entries for an invoice
- `getRectificativaForInvoice(String invoiceId)` — find rectificativa that corrects a given invoice (for the "corrected by" link)

### InvoiceRepositoryImpl Extensions

**Modified:**
- `issueInvoice()` — accept and store payment entries

**New:**
- `voidInvoice()` — orchestrate anulación hash computation + status update
- `issueRectificativa()` — orchestrate corrective invoice creation + original status update

### Mapper Updates

- `InvoiceMapper` updated to map `rectifiedInvoiceId`, `correctionMethod`, and `payments` between domain and data layers

---

## Hash Chain Implications

### Anulación
- Uses `InvoiceHashService.computeAnulacionHash()` (different formula — no tax/amount fields)
- Creates a new hash record in the SAME series chain as the original invoice
- The anulación record references the original invoice but is NOT a new invoice

### Rectificativa
- Uses `InvoiceHashService.computeAltaHash()` (standard formula — it IS a new invoice)
- Creates a hash record in the DERIVED series chain ("RA" prefix)
- Has its own sequential numbering within the "RA" series
- The rectificativa invoice's `rectifiedInvoiceId` field links back to the original

### Hash Record Table

The existing `InvoiceHashes` table has a `unique()` constraint on `invoiceId`. Anulación records reference the SAME invoice as the original alta record, which would violate this constraint.

**Solution:** Add a `recordType` text column (`"alta"` or `"anulacion"`) to `InvoiceHashes`. Remove the `unique()` constraint on `invoiceId` and update the primary key to `{seriesPrefix, sequenceNumber}` (already the current PK — no change needed there). The combination of `invoiceId` + `recordType` is unique but not enforced as a DB constraint — validated at the DAO level.

**Anulación sequenceNumber:** The `sequenceNumber` in `InvoiceHashes` is a **chain sequence counter**, NOT the invoice's `sequentialNumber`. An anulación record gets the NEXT sequence number in the series chain. For example:
- Invoice AF2-000001 issued → hash record with `sequenceNumber: 1` (alta)
- Invoice AF2-000002 issued → hash record with `sequenceNumber: 2` (alta)
- Invoice AF2-000001 voided → hash record with `sequenceNumber: 3` (anulacion)

The chain sequence is independent from invoice numbering. This means `getLastHashForSeries()` returns the record with the highest `sequenceNumber`, regardless of type. The anulación hash chains to the previous record's hash just like an alta would.

This means:
- An invoice can have two hash records: one alta (when issued) and one anulación (when voided)
- `getFullChain()` returns both record types ordered by `sequenceNumber`
- `VerifyHashChainUseCase` must handle both record types when recomputing hashes (alta uses `computeAltaHash`, anulación uses `computeAnulacionHash`)

### AEAT TipoFactura String Values for Hash Computation

The `buildAltaInput` method's `TipoFactura` field uses these AEAT-mandated string values:
- `InvoiceType.f1` → `"F1"`
- `InvoiceType.f2` → `"F2"`
- `InvoiceType.r1` → `"R1"`
- `InvoiceType.r5` → `"R5"`

These are the literal values used in the hash input string. Getting these wrong produces legally invalid hashes.

### Display Number Format

Rectificativa invoices use the derived series prefix + invoice type + zero-padded number:
- `"RA"` prefix + `"R5"` type + `"000001"` → `"RAR5-000001"`
- `"RA"` prefix + `"R1"` type + `"000001"` → `"RAR1-000001"`

The existing `displayNumber` getter on `Invoice` must be updated to handle R1/R5 types. The pattern remains: `$seriesPrefix$type-$paddedNumber`.

### Existing Code Changes

- The existing `VoidInvoiceUseCase` (thin delegate to repository) will be **replaced** with the richer version described above (validation, hash computation, business config lookup).
- The `InvoiceRepository.voidInvoice()` return type changes from `Either<Failure, void>` to `Either<Failure, VoidResult>`.
- Multiple payment entries of the same method ARE allowed in splits (e.g., two separate cash entries). Change calculation sums ALL cash entries and compares against the total minus all card entries.

---

## Validation Rules Summary

| Rule | Enforced In |
|------|-------------|
| Payments must cover total amount | ProcessSaleUseCase |
| Card payments cannot produce change | ProcessSaleUseCase |
| Only `paid` invoices can be voided | VoidInvoiceUseCase |
| Only `paid` invoices can be rectified | IssueRectificativaUseCase |
| R5 sustitución cannot exceed 3,000€ | IssueRectificativaUseCase |
| R1 requires clientId | IssueRectificativaUseCase |
| Diferencias: negative quantity allowed | IssueRectificativaUseCase |
| Sustitución: total must be positive | IssueRectificativaUseCase |
| F2 original → R5, F1 original → R1 | IssueRectificativaUseCase |
| Clock manipulation guard | All use cases (existing pattern) |
| @Assert on Invoice entity | Invoice constructor (compile-time-ish) |

---

## Error Handling

| Failure | Trigger | UI Response |
|---------|---------|-------------|
| `InsufficientPayment` | Payments don't cover total | Show error, stay on payment sheet |
| `CardPaymentExceedsShare` | Card amount > remaining | Show error, adjust amount |
| `InvoiceNotFound` | Invalid invoice ID | Show error, go back |
| `InvalidInvoiceStatusForVoid` | Trying to void non-paid invoice | Show error, buttons already hidden |
| `InvalidInvoiceStatusForRectificativa` | Trying to rectify non-paid invoice | Show error, buttons already hidden |
| `RectificativaExceedsSimplifiedLimit` | R5 sustitución > 3,000€ | Prompt for client, upgrade to R1 |
| `ClientRequiredForR1` | R1 without clientId | Navigate to client picker |
| `ClockManipulationDetected` | System clock moved backward | Show security warning |

---

## Testing Strategy

### Unit Tests
- `ProcessSaleUseCase`: payment validation, change calculation, split scenarios, edge cases
- `VoidInvoiceUseCase`: status validation, hash computation, chain integrity
- `IssueRectificativaUseCase`: R1/R5 determination, series derivation, limit validation, both correction methods
- `TaxBreakdownCalculator`: negative quantities produce correct breakdowns
- `PaymentEntry`: basic value object tests

### Widget Tests
- Payment bottom sheet: mode switching, numpad input, split flow, quick amounts
- Invoice detail: button visibility per status, void confirmation dialog, corrected-by link
- Rectificativa wizard: step navigation, item editing, summary display

### Integration Tests
- Full checkout flow: cart → payment → invoice issued as paid
- Void flow: issue invoice → void → verify hash chain
- Rectificativa flow: issue invoice → rectify (S and I) → verify both invoices + hash chain
- Split payment: multiple methods → verify all payment records stored
- R5 limit upgrade: F2 correction exceeding 3,000€ → R1 with client
