# Phase 4: Settings Context — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the Settings bounded context — singleton aggregate (`BusinessConfig`), migrate `invoiceSeriesPrefix` to `InvoiceSeries`, move NIF validation from BLoC to use case, add entity behavior, and define 2 domain events.

**Architecture:** `BusinessConfig` is a singleton aggregate (upserted, no ID). It already uses `SpanishTaxId` and `Province` value objects. Main fix: move NIF parsing from `BusinessSettingsBloc` (logic leak) into the use case.

**Tech Stack:** Dart 3.11, fpdart 1.1, freezed, flutter_bloc, mocktail

**Prerequisite:** Phase 0-3 merged (especially `InvoiceSeries` from Phase 3 which was placed in `mollar_core`).

**Reference:** `DDD_RULES.md` Sections 1 (Settings glossary), 3-6, 9 (logic leak smell test)

---

## Branches (4 total)

### Branch 1: `refactor/settings-value-objects`

**Scope:** Migrate `BusinessConfig.invoiceSeriesPrefix` from `String` to `InvoiceSeries`. Move NIF validation out of BLoC.

**Tasks:**
- [ ] Change `BusinessConfig.invoiceSeriesPrefix` from `String` to `InvoiceSeries` (uses VO from `mollar_core`, created in Phase 3 — no circular dependency).
- [ ] Run `melos run generate`.
- [ ] Update `BusinessConfigRepositoryImpl`: map `InvoiceSeries.fromTrusted()` from DB, extract `.value` for writes.
- [ ] Refactor `SaveBusinessConfigUseCase`: accept raw `String` params (not `BusinessConfig`). Parse NIF via `SpanishTaxId.parse()` and construct `InvoiceSeries` inside the use case. Currently `BusinessSettingsBloc._onSave()` does this at L48-69.
- [ ] Create `SaveBusinessConfigParams` with raw `String` fields.
- [ ] Refactor `BusinessSettingsBloc._onSave()`: remove NIF parsing (L48-54) and `BusinessConfig` construction (L57-69). Simply dispatch `SaveBusinessConfigParams` to use case.
- [ ] Update tests: `business_config_test.dart` for `InvoiceSeries` field, use case test for new params + NIF validation, BLoC test for simplified logic.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 2: `refactor/settings-aggregates`

**Scope:** Enrich `BusinessConfig` entity with domain behavior.

**Tasks:**
- [ ] Add `const BusinessConfig._();` private named constructor.
- [ ] Add `bool get isComplete` — checks all required fields are non-empty (used by onboarding guard).
- [ ] Add `String get fullAddress` — combines street, postalCode, city, province into formatted string.
- [ ] Run `melos run generate`.
- [ ] Test `isComplete` (true with all fields, false with missing fields) and `fullAddress`.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 3: `refactor/settings-domain-events`

**Scope:** 2 domain events for business configuration.

**Events:**
- `BusinessConfigured` (first-time setup: nif, nombreRazon)
- `BusinessConfigUpdated` (subsequent updates: nif)

**Tasks:**
- [ ] Add `uuid` dependency to `mollar_business_domain/pubspec.yaml`.
- [ ] Create `BusinessConfigured extends DomainEvent` in `mollar_business_domain/lib/src/events/`.
- [ ] Create `BusinessConfigUpdated extends DomainEvent`.
- [ ] Export from barrel.
- [ ] Test both events: field population, `toPayload()`, `eventType`.
- [ ] Add `EventBus` to `SaveBusinessConfigUseCase`. Check if first-time (config was null) → publish `BusinessConfigured`, else → publish `BusinessConfigUpdated`.
- [ ] Update DI in `settings_injection.dart`.
- [ ] Update use case tests: verify correct event published.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 4: `refactor/settings-ubiquitous-lang`

**Tasks:**
- [ ] Verify code names: `BusinessConfig` matches glossary.
- [ ] Add Spanish doc comments: `/// NIF/CIF del negocio emisor`, `/// Nombre o razón social`, `/// Serie para numeración de facturas`.
- [ ] `melos run analyze` && `melos run test`.
