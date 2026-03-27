# Phase 3: Invoice Context — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the Invoice bounded context — the richest and most complex domain. Migrate all monetary fields to `Money`, create `InvoiceSeries` VO, add 9+ aggregate behavior methods, extract `VerifactuTimestamp` domain service, define 4 domain events, and move business logic out of `RectificativaBloc`.

**Architecture:** Invoice is the main aggregate root with children: `InvoiceLineItem[]`, `TaxBreakdown[]`, `PaymentEntry[]`, `InvoiceHash`. All monetary `double` fields (10+) migrate to `Money`. Domain services are formalized (hash, tax calculator, QR, timestamp).

**Tech Stack:** Dart 3.11, fpdart 1.1, freezed, drift, crypto (SHA-256)

**Prerequisite:** Phase 0 + Phase 1 + Phase 2 merged (especially `Money` from Phase 0).

**Reference:** `DDD_RULES.md` Sections 1 (Invoice glossary), 3-7, Verifactu Hash Chain section

**CRITICAL:** Changes to hash computation logic must be mathematically verified. `Money.toFixedString()` produces the same `toStringAsFixed(2)` output as raw doubles, but verify with existing hash test vectors.

---

## Branches (5 total)

### Branch 1: `refactor/invoice-value-objects`

**Scope:** Create `InvoiceSeries` VO. Migrate ALL monetary doubles to `Money` across Invoice entities, services, use cases, and repository interfaces.

**Key decision (AD-3):** Keep `totalAmount` as a stored `Money` field (needed for deterministic hash). Add `computedTotal` as a validation getter.

**Key decision (AD-1):** `InvoiceSeries` lives in `mollar_core` (not `mollar_invoice_domain`) because `BusinessConfig` also needs it.

**Tasks:**
- [ ] Create `InvoiceSeries` VO in `mollar_core/lib/src/value_objects/` — `create(String)` validates non-empty, uppercase, alphanumeric. `fromTrusted()`. Export from barrel.
- [ ] Test `InvoiceSeries`: empty rejection, special chars, lowercase normalization, valid creation.
- [ ] Change `Invoice.seriesPrefix` from `String` to `InvoiceSeries`.
- [ ] Change `Invoice.totalAmount` from `double` to `Money`.
- [ ] Change `Invoice.totalTax` from `double` to `Money`.
- [ ] Change `InvoiceLineItem.unitPrice` from `double` to `Money`.
- [ ] Change `InvoiceLineItem.totalPrice` return from `double` to `Money`.
- [ ] Change `PaymentEntry.amount` from `double` to `Money`.
- [ ] Change `TaxBreakdown.baseImponible` from `double` to `Money`.
- [ ] Change `TaxBreakdown.cuotaIva` from `double` to `Money`.
- [ ] Change `SaleResult.change` from `double` to `Money`.
- [ ] Export `InvoiceSeries` from `mollar_core` barrel (shared across contexts).
- [ ] Run `melos run generate` for all affected packages.
- [ ] Update `TaxBreakdownCalculator`: use `Money` internally and in result.
- [ ] Update `InvoiceHashService`: params `totalTax`/`totalAmount` → `Money`, use `money.toFixedString()` for hash input.
- [ ] Update `InvoiceQrService`: `totalAmount` → `Money`.
- [ ] Update `HashChainLink.totalTax`/`totalAmount` → `Money`.
- [ ] Update `InvoiceRepository` interface: `issueInvoice()` and `issueRectificativa()` signatures.
- [ ] Update `IssueInvoiceUseCase`: `_f2MaxAmount` → `Money`, comparisons use `Money.>=`.
- [ ] Update `ProcessSaleUseCase`: payment sums use `Money` arithmetic.
- [ ] Update `IssueRectificativaUseCase`: amount checks use `Money`.
- [ ] Update `InvoiceRepositoryImpl`: `Money.fromTrusted()`/`InvoiceSeries.fromTrusted()` in reads, `.value`/`.toFixedString()` in writes.
- [ ] Update `InvoiceHashRepositoryImpl` for `Money` in `HashChainLink`.
- [ ] **VERIFY:** Run existing hash service tests — the hash output must be IDENTICAL. `Money.toFixedString()` must produce same strings as `double.toStringAsFixed(2)`.
- [ ] Update ALL Invoice tests (services, use cases, repository).
- [ ] `melos run analyze` && `melos run test` — ALL must pass, especially hash tests.

---

### Branch 2: `refactor/invoice-aggregates`

**Scope:** Add 9+ domain behavior methods to Invoice. Move business logic from BLoCs and use cases to entity.

**Tasks:**
- [ ] Verify `Invoice` already has `const Invoice._()` — if not, add it.
- [ ] Add `Money get computedTotal` — `lineItems.fold(Money.zero, (sum, item) => sum + item.totalPrice)`. Validation getter, does NOT replace stored `totalAmount`.
- [ ] Add `bool get isFullyPaid` — `payments.fold(Money.zero, (sum, p) => sum + p.amount) >= totalAmount`.
- [ ] Add `Money get totalPaid` — sum of payment amounts.
- [ ] Add `Money get remainingBalance` — `totalAmount - totalPaid`.
- [ ] Add `bool get isRectificativa` — `invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5`.
- [ ] Add `bool get isSimplified` — `invoiceType == InvoiceType.f2 || invoiceType == InvoiceType.r5`.
- [ ] Add `bool get canBeVoided` — `status == InvoiceStatus.paid` (replaces check in `VoidInvoiceUseCase`).
- [ ] Add `bool get canBeRectified` — `status == InvoiceStatus.paid` (replaces check in `IssueRectificativaUseCase`).
- [ ] Add `InvoiceType get rectificativaType` — `isSimplified ? InvoiceType.r5 : InvoiceType.r1` (replaces logic in `RectificativaBloc` and `IssueRectificativaUseCase`).
- [ ] Run `melos run generate`.
- [ ] Refactor `RectificativaBloc._onProceedToConfirm()`: remove inline series prefix derivation and rectType detection. Use `original.rectificativaType` and `InvoiceSeries.create('R${original.seriesPrefix.value}')`. Keep `TaxBreakdownCalculator` usage for preview (AD-5).
- [ ] Refactor `IssueRectificativaUseCase`: use `original.isSimplified`, `original.rectificativaType`, `original.canBeRectified`.
- [ ] Refactor `VoidInvoiceUseCase`: use `invoice.canBeVoided`.
- [ ] Create `core/mollar_invoice_domain/test/entities/invoice_behavior_test.dart` covering ALL new getters.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 3: `refactor/invoice-domain-events`

**Scope:** 4 domain events wired into Invoice use cases.

**Events:**
- `InvoiceIssued` (invoiceId, seriesPrefix, invoiceType, totalAmount, clientId)
- `InvoiceVoided` (invoiceId, anulacionHash)
- `RectificativaIssued` (rectificativaId, originalInvoiceId, correctionMethod)
- `PaymentApplied` (invoiceId, paymentMethod, amount)

**Tasks:**
- [ ] Create all 4 event classes in `mollar_invoice_domain/lib/src/events/`.
- [ ] Export from barrel.
- [ ] Test all 4: field population, `toPayload()`, `eventType`.
- [ ] Add `EventBus` to `IssueInvoiceUseCase`. Publish `InvoiceIssued` on success.
- [ ] Add `EventBus` to `ProcessSaleUseCase`. Publish `InvoiceIssued` + `PaymentApplied` per payment.
- [ ] Add `EventBus` to `VoidInvoiceUseCase`. Publish `InvoiceVoided`.
- [ ] Add `EventBus` to `IssueRectificativaUseCase`. Publish `RectificativaIssued`.
- [ ] Update DI in `invoice_injection.dart`.
- [ ] Update use case tests: mock EventBus, verify publishing.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 4: `refactor/invoice-domain-services`

**Scope:** Extract `_formatGeneratedAt` into `VerifactuTimestamp` domain service. Verify existing services follow pattern.

**Tasks:**
- [ ] Create `VerifactuTimestamp` in `mollar_invoice_domain/lib/src/services/verifactu_timestamp.dart` — static `format(DateTime)` method producing ISO 8601 + timezone offset.
- [ ] Export from barrel.
- [ ] Refactor `IssueInvoiceUseCase`: remove `_formatGeneratedAt`, use `VerifactuTimestamp.format()`.
- [ ] Refactor `VoidInvoiceUseCase`: same.
- [ ] Refactor `IssueRectificativaUseCase`: same.
- [ ] Verify `InvoiceHashService` registered as const singleton in DI.
- [ ] Verify `TaxBreakdownCalculator` registered as const singleton in DI.
- [ ] Verify `InvoiceQrService` registered as const singleton in DI.
- [ ] Test `VerifactuTimestamp.format()`: output format, timezone offset, ISO compliance.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 5: `refactor/invoice-ubiquitous-lang`

**Tasks:**
- [ ] Verify code names match glossary: `Invoice`, `InvoiceLineItem`, `TaxBreakdown`, `PaymentEntry`, `InvoiceHash`, `InvoiceSeries`.
- [ ] Mark `InvoiceSeries` as ✅ DONE in DDD_RULES.md.
- [ ] Add Spanish doc comments: `/// Desglose fiscal por tipo de IVA`, `/// Huella SHA-256 de la cadena Verifactu`, `/// Factura rectificativa`.
- [ ] `melos run analyze` && `melos run test`.
