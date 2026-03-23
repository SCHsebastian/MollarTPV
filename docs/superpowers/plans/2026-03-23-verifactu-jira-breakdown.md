# Verifactu Compliance — Jira Task Breakdown

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement each Epic's detailed plan task-by-task.

**Goal:** Full Spanish Verifactu tax compliance for Mollar TPV, from local invoice generation to AEAT submission.

**Architecture:** Offline-first, one invoice series per device, Verifactu mode only (immediate submission when online, queued when offline). Each Epic below maps to a Jira Epic. Stories within each Epic are ordered by dependency.

**Spec:** `docs/superpowers/specs/2026-03-23-verifactu-compliance-design.md`

**Current state:** Drift schema v2, 87 passing tests, basic invoice CRUD exists without Verifactu fields.

---

## Phase 1 — Verifactu Compliance (Single Device)

---

### Epic 1: Business Settings & Device Identity

**Goal:** Business emitter data (NIF, name, address) and device series prefix stored locally. First-launch onboarding blocks app until configured. Client directory for F1 invoices.

**Depends on:** Nothing (foundation for everything else)

#### Stories

**SP1-1: NIF/CIF/NIE Validator**
- Create `lib/core/core_domain/validators/spanish_tax_id_validator.dart`
- Create `test/core/core_domain/validators/spanish_tax_id_validator_test.dart`
- Two-layer validation: regex format check + control digit/letter verification
- Supports NIF (DNI), NIE, and CIF formats
- Pure Dart, no dependencies — unit testable in isolation
- **Acceptance:** All valid/invalid NIF/NIE/CIF test cases pass

**SP1-2: BusinessConfig & Client Entities + Drift Tables**
- Create `lib/core/core_domain/entities/business_config.dart` (freezed)
- Fields: nif, nombreRazon, nombreComercial?, street, postalCode, city, province, countryCode, invoiceSeriesPrefix, installationNumber, softwareId, softwareVersion, softwareName
- Create `lib/core/core_domain/entities/client.dart` (freezed)
- Fields: id, nif, name, street?, postalCode?, city?, province?
- Create Drift tables `business_config` and `clients` in `lib/features/feature_settings/data/tables/settings_tables.dart`
- Drift migration v2 → v3 (both tables in same migration)
- **Acceptance:** Both entities compile, both tables created, migration runs without errors

**SP1-3: BusinessConfig Repository & DAO**
- Create `lib/features/feature_settings/domain/repositories/business_config_repository.dart` (interface)
- Create `lib/features/feature_settings/data/datasources/business_config_dao.dart`
- Create `lib/features/feature_settings/data/repositories/business_config_repository_impl.dart`
- Operations: get(), save(), exists()
- Singleton config — only one row ever exists
- **Acceptance:** Can save and retrieve business config from Drift

**SP1-4: Client Repository & DAO**
- Create `lib/core/core_domain/repositories/client_repository.dart` (interface in core — shared by settings and invoice)
- Create `lib/features/feature_settings/data/datasources/client_dao.dart`
- Create `lib/features/feature_settings/data/repositories/client_repository_impl.dart`
- Operations: getAll(), getById(), search(query), create(), update(), delete()
- NIF validated via SpanishTaxIdValidator before save
- **Acceptance:** CRUD operations work, search by name/NIF works

**SP1-5: Settings Feature DI Registration**
- Create `lib/features/feature_settings/di/settings_injection.dart`
- Register: DAOs, repositories, use cases, blocs
- Hook into `lib/app/di/injection.dart`
- **Acceptance:** All settings dependencies resolve correctly

**SP1-6: Business Settings Page (UI)**
- Create `lib/features/feature_settings/presentation/pages/business_settings_page.dart`
- Form: NIF (validated), business name, trade name, address fields, series prefix (single letter dropdown A-Z), installation number
- Edit mode for existing config
- Create `lib/features/feature_settings/presentation/bloc/business_settings_bloc.dart` + events + states
- **Acceptance:** Can fill form, save, and see saved data on re-open

**SP1-7: First-Launch Onboarding Gate**
- Modify `lib/app/scaffold/app_scaffold.dart` or router
- On app start, check if BusinessConfig exists
- If not → redirect to onboarding page (business settings form, required fields enforced)
- Block all other navigation until config is saved
- **Acceptance:** Fresh install forces onboarding. After saving, app works normally.

**SP1-8: Client Management Page (UI)**
- Create `lib/features/feature_settings/presentation/pages/client_list_page.dart`
- Searchable list of clients with add/edit/delete
- Client form dialog with NIF validation
- Accessible from settings/app drawer
- **Acceptance:** Can add, search, edit, and delete clients

**SP1-9: Settings Route Registration**
- Create `lib/features/feature_settings/routes/settings_routes.dart`
- Routes: `/settings`, `/settings/clients`
- Add to app router
- **Acceptance:** Navigation to settings and client management works

---

### Epic 2: Invoice Numbering, Tax Breakdown & Invoice Types

**Goal:** Invoices get sequential numbers per series, tax breakdowns computed and stored per IVA rate, F1/F2 types supported with client requirement enforcement.

**Depends on:** Epic 1 (needs BusinessConfig for series prefix, Client for F1)

#### Stories

**SP2-1: InvoiceType Enum & Updated Invoice Entity**
- Modify `lib/features/feature_invoice/domain/entities/invoice.dart`
- Add fields: seriesPrefix, sequentialNumber, invoiceType (F1/F2), clientId?, totalAmount, totalTax, generatedAt
- Add displayNumber getter (e.g., `AF2-000001`)
- Note: `currentHash` and `previousHash` are NOT added here — they arrive in SP3 as computed/joined fields from `invoice_hashes` table
- Update InvoiceStatus enum: keep `cancelled` for backward compat with existing DB rows, add `annulled`, `corrected`. Remove `draft` (cart serves as draft).
- Regenerate freezed
- Note: Prices in this system are **tax-inclusive** (PVP). All tax computations derive base from the inclusive price.
- **Acceptance:** Entity compiles with all new fields. Existing invoices with `cancelled`/`draft` status still deserialize correctly.

**SP2-2: TaxBreakdown Entity**
- Create `lib/features/feature_invoice/domain/entities/tax_breakdown.dart` (freezed)
- Fields: ivaType, tipoImpositivo, baseImponible, cuotaIva
- **Acceptance:** Entity compiles

**SP2-3: Tax Breakdown Computation Service**
- Create `lib/core/core_domain/services/tax_breakdown_service.dart`
- Create `test/core/core_domain/services/tax_breakdown_service_test.dart`
- Input: List<InvoiceLineItem> → Output: List<TaxBreakdown> + totalAmount + totalTax
- Groups line items by IVA rate, computes base and cuota per group
- Banker's rounding to 2 decimal places
- **Test cases:** single rate, multiple rates, mixed rates, exento, rounding edge cases
- **Acceptance:** All tax computation tests pass, including worked example (€25.00 haircut @ 21% → base €20.66, cuota €4.34)

**SP2-4: Invoice Counter Table & Sequential Numbering**
- Create Drift table `invoice_counters` (series_prefix PK, last_number int)
- Add to `lib/features/feature_invoice/data/tables/invoice_tables.dart`
- Modify InvoiceDAO: atomic counter increment inside invoice insertion transaction
- Drift migration v3 → v4
- **Acceptance:** Each invoice gets the next sequential number, never duplicated even under concurrent access

**SP2-5: Invoice Tax Breakdowns Table**
- Create Drift table `invoice_tax_breakdowns` (invoiceId FK, ivaType, tipoImpositivo, baseImponible, cuotaIva)
- Alter `invoices` table: add seriesPrefix, sequentialNumber, invoiceType, clientId, totalAmount, totalTax, generatedAt columns
- Include in v4 migration
- **Acceptance:** Tables created, migration runs

**SP2-6: Update IssueInvoiceUseCase**
- Modify `lib/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart`
- New params: invoiceType, clientId (required if F1)
- Compute tax breakdowns via TaxBreakdownService
- Get series prefix from BusinessConfig
- Assign sequential number
- Store totalAmount, totalTax, generatedAt
- Validate: if total > 3000€ and no clientId → return Failure
- **Acceptance:** Use case produces correctly numbered invoices with tax breakdowns

**SP2-7: Update Invoice Repository & DAO**
- Modify repository impl to persist new fields + tax breakdowns
- Modify DAO queries to join tax breakdowns when fetching invoices
- Update existing tests
- **Acceptance:** Full round-trip: issue → persist → fetch with all new fields intact

**SP2-8: F1/F2 Toggle in Checkout UI**
- Modify POS checkout flow (CartBloc or new CheckoutBloc)
- Default: F2 (simplificada)
- Toggle to F1: shows client picker (search existing + add new inline)
- If cart total > 3,000€: force F1, show client picker automatically
- **Acceptance:** Can issue F1 with client and F2 without. >3000€ blocks without client.

**SP2-9: Update Invoice List & Detail Pages**
- Show invoice number (e.g., `AF2-000001`) instead of UUID
- Show invoice type badge (F1/F2)
- Show tax breakdown section in detail page
- Show client info for F1 invoices
- **Acceptance:** UI reflects all new invoice data

---

### Epic 3: SHA-256 Hash Chain

**Goal:** Every invoice is cryptographically chained to the previous one via SHA-256. Chain integrity can be verified.

**Depends on:** Epic 2 (needs invoice numbering, tax breakdown, generatedAt)

#### Stories

**SP3-1: Invoice Hash Service (Alta + Anulación)**
- Create `lib/core/core_domain/services/invoice_hash_service.dart`
- Create `test/core/core_domain/services/invoice_hash_service_test.dart`
- **Two hash formulas implemented:**
  - **Registro de Alta:** `IDEmisorFactura={nif}&NumSerieFactura={series}&FechaExpedicionFactura={DD-MM-YYYY}&TipoFactura={F1|F2}&CuotaTotal={totalTax}&ImporteTotal={totalAmount}&Huella={previousHash}&FechaHoraHusoGenRegistro={ISO8601}`
  - **Registro de Anulación:** `IDEmisorFacturaAnulada={nif}&NumSerieFacturaAnulada={series}&FechaExpedicionFacturaAnulada={DD-MM-YYYY}&Huella={previousHash}&FechaHoraHusoGenRegistro={ISO8601}`
- Pure functions, no side effects. Computes SHA-256 via `crypto` package, returns 64-char hex string
- **Must-verify before implementation:** Check exact field names, order, hex case (lower/upper), and `NumSerieFactura` content against official AEAT PDF (`Veri-Factu_especificaciones_huella_hash_registros.pdf`)
- **Acceptance:** Deterministic hash output for both Alta and Anulación, unit tests with known inputs/outputs

**SP3-2: Invoice Hashes Drift Table**
- Create Drift table `invoice_hashes` (invoiceId FK, seriesPrefix, sequenceNumber, previousHash?, currentHash, computedAt)
- Drift migration v4 → v5
- **Acceptance:** Table created, migration runs

**SP3-3: Hash Chain DAO Operations**
- Add to InvoiceDAO: getLastHashForSeries(prefix), insertHash(), getFullChain(prefix)
- **Acceptance:** Can store and retrieve hashes in order

**SP3-4: Expose Hash Fields on Invoice Entity via Join**
- Modify Invoice DAO: when fetching invoices, join from `invoice_hashes` to populate `currentHash` and `previousHash`
- Add `currentHash` and `previousHash` as nullable fields on Invoice entity (null for pre-hash invoices)
- Modify Invoice repository impl to map joined data
- **Acceptance:** Fetched invoices include their hash data. Pre-existing invoices (without hashes) return null for hash fields.

**SP3-5: Integrate Hash into Invoice Issuance**
- Modify IssueInvoiceUseCase: after creating invoice, compute hash using previous hash from same series
- Store hash in `invoice_hashes` table (same transaction)
- First invoice in series: previousHash = empty string
- **Acceptance:** Every issued invoice has a hash chained to the previous one

**SP3-6: Verify Hash Chain Use Case**
- Create `lib/features/feature_invoice/domain/usecases/verify_hash_chain_use_case.dart`
- Create `test/features/feature_invoice/domain/usecases/verify_hash_chain_use_case_test.dart`
- Walks the full chain for a series, recomputes each hash, confirms integrity
- Returns: valid, or list of broken links
- **Acceptance:** Detects tampering (modified invoice data), detects missing records

**SP3-7: Chain Verification on App Startup**
- Run VerifyHashChainUseCase on app startup (background, non-blocking)
- If chain broken → show warning dialog, log audit event
- Performance strategy: verify only since last verified checkpoint (not full chain every time). Store last verified sequence number.
- **Acceptance:** Broken chain is detected and surfaced to user. Startup verification completes in < 2 seconds for 10,000 invoices.

**SP3-8: Clock Manipulation Detection**
- Before issuing invoice, compare DateTime.now() with last invoice's generatedAt
- If current time < last invoice time → block issuance, show error
- **Acceptance:** Cannot issue invoice with timestamp before the previous one

---

### Epic 4: QR Code & PDF Receipt

**Goal:** Every invoice generates a QR code with AEAT verification URL. PDF receipt with QR, tax breakdown, and VERI*FACTU legend. Print support.

**Depends on:** Epic 3 (QR needs hash, receipt shows hash)

#### Stories

**SP4-1: QR URL Generation Service**
- Create `lib/core/core_domain/services/invoice_qr_service.dart`
- Create `test/core/core_domain/services/invoice_qr_service_test.dart`
- Pure function: invoice data + BusinessConfig → AEAT verification URL string
- URL format: `{baseUrl}?nif={NIF}&numserie={series}&numero={seqNum}&importe={total}&fecha={DD-MM-YYYY}`
- Note: `fecha` uses DD-MM-YYYY (same as hash). The XML uses YYYY-MM-DD (different — per XSD schema).
- Base URL from environment config (sandbox vs production)
- **Acceptance:** Generates correct URL for known inputs, date in DD-MM-YYYY format

**SP4-2: Receipt PDF Template**
- Create `lib/features/feature_invoice/presentation/widgets/receipt_template.dart`
- Uses `printing` package to build PDF document
- Sections: business header, invoice number + date, line items, tax breakdown, total, QR code (30-40mm), VERI*FACTU legend
- Supports 58mm and 80mm thermal paper widths
- **Acceptance:** PDF renders correctly with all sections

**SP4-3: QR Widget for Invoice Detail Page**
- Add QR code display to invoice detail page using `qr_flutter`
- Shows the AEAT verification URL as scannable QR
- **Acceptance:** QR visible in invoice detail, scannable by phone

**SP4-4: Print Invoice Use Case**
- Create `lib/features/feature_invoice/domain/usecases/print_invoice_use_case.dart`
- Generates PDF via receipt template, sends to printer via `printing` package
- Stores PDF path locally for reprint
- **Acceptance:** Can print receipt, can reprint from invoice detail

**SP4-5: Auto-Print on Checkout**
- After successful invoice issuance, automatically trigger print
- Show print preview/dialog
- Handle printer not available gracefully
- **Acceptance:** Receipt prints after checkout, graceful error if no printer

**SP4-6: Export Invoice to PDF (replace stub)**
- Replace existing stub in `ExportInvoiceUseCase` with real PDF generation
- Save PDF to device storage, return file path
- Share via system share sheet
- **Acceptance:** Export button in invoice detail produces a downloadable/shareable PDF

---

### Epic 5: Rectificativas & Audit Log

**Goal:** Corrective invoices (not just status flip). Hash-chained audit event log for system lifecycle events.

**Depends on:** Epic 3 (needs hash chain for both invoices and events)

#### Stories

**SP5-1: Corrective Invoice Fields**
- Add to Invoice entity: rectifiedInvoiceNumber?, correctionType? (R1 only for Phase 1)
- Alter `invoices` Drift table, migration v5 → v6
- **Acceptance:** Fields added, migration runs

**SP5-2: Issue Corrective Invoice Use Case**
- Create `lib/features/feature_invoice/domain/usecases/issue_corrective_invoice_use_case.dart`
- Creates a new invoice (R1 type) with negative amounts referencing the original
- New record in hash chain (not a mutation of original)
- Original invoice status updated to `corrected`
- **Acceptance:** Corrective invoice is hash-chained, original is untouched except status

**SP5-3: Replace VoidInvoice with Annulation Flow**
- Modify `VoidInvoiceUseCase`: instead of flipping status, create a Registro de Anulación
- New hash-chained record referencing the original
- Original invoice status updated to `annulled`
- Remove direct status mutation from repository
- **Acceptance:** Void creates a new record, old record unmodified except status flag

**SP5-4: EventLog Entity & Drift Table**
- Create `lib/core/core_domain/entities/event_log.dart` (freezed)
- Fields: id, eventType (enum), timestamp, details, previousHash?, currentHash
- Create Drift table `event_logs` in new `lib/core/core_data/tables/event_log_tables.dart`
- Include in v6 migration
- **Acceptance:** Entity and table created

**SP5-5: Event Log Service (with Event Hash Computation)**
- Create `lib/core/core_domain/services/event_log_service.dart`
- Create `test/core/core_domain/services/event_log_service_test.dart`
- **Implements its own hash formula** (distinct from invoice hash in SP3-1):
  - `NIF={nif}&IDEvento={eventId}&IdSistemaInformatico={softwareId}&Version={version}&NumeroInstalacion={installationNumber}&TipoEvento={eventType}&HuellaEvento={previousEventHash}&FechaHoraHusoGenRegistro={ISO8601}`
- Independent hash chain from invoices
- Operations: logEvent(), getEvents(), verifyEventChain()
- **Acceptance:** Events are hash-chained with correct formula, chain is verifiable, unit tests pass

**SP5-6: Lifecycle Event Logging**
- Integrate event log service with AppLifecycleListener
- Log: appStarted, appClosed events automatically
- Log: invoiceIssued, invoiceCorrected from invoice blocs
- Log: hashChainBreakDetected from chain verification
- **Acceptance:** Events logged automatically on app open/close and invoice operations

**SP5-7: Operational Summary (every 6 hours)**
- Background timer: every 6 hours of continuous operation, generate summary event
- Summary: invoice count, total amount, chain status since last summary
- Also generate on controlled app close
- **Acceptance:** Summary events appear in event log at regular intervals

**SP5-8: Corrective Invoice UI**
- Add "Issue Correction" button to invoice detail page (for issued/paid invoices)
- Shows form with correction reason, amount adjustment
- Replace "Void" button behavior to use annulation flow
- **Acceptance:** Can correct and annul invoices from the UI, both produce new chained records

---

### Epic 6: XML Generation & AEAT Submission

**Goal:** Generate SIF-GE XML per AEAT schema. Submit via SOAP/HTTPS. Connectivity-aware queue with retry.

**Depends on:** Epic 3, 4, 5 (needs hash, QR data, audit log)

#### Stories

**SP6-1: Add Dependencies**
- Add `connectivity_plus` and `xml` packages to pubspec.yaml
- **Acceptance:** Packages resolve and import correctly

**SP6-2: Incremental Drift Migrations Strategy**
- Replace destructive migration strategy in `lib/core/core_data/database/app_database.dart` with proper incremental migrations
- Implement step-by-step `onUpgrade` handler for v2→v3→v4→v5→v6→v7
- Critical: once hash-chained data exists, it cannot be destroyed
- **Acceptance:** App upgrades from any schema version to latest without data loss. Existing invoices preserved.

**SP6-3: XML Generation Service**
- Create `lib/features/feature_invoice/data/services/xml_generation_service.dart`
- Create `test/features/feature_invoice/data/services/xml_generation_service_test.dart`
- Builds SIF-GE XML string from Invoice + BusinessConfig + Hash
- Includes: Cabecera, RegistroFactura, IDFactura, Desglose, Encadenamiento, SistemaInformatico
- F1 invoices include Destinatario block
- Validate against AEAT XSD schema if available
- **Acceptance:** Generated XML is well-formed and matches expected structure for known inputs

**SP6-4: Pending Submissions Drift Table**
- Create Drift table `pending_submissions` (id, invoiceId FK, xmlContent, status enum, attempts, lastAttemptAt?, aeatCsv?, errorCode?)
- Drift migration v6 → v7
- **Acceptance:** Table created, migration runs

**SP6-5: AEAT Certificate Authentication (Spike)**
- Research AEAT sandbox/production TLS client certificate requirements
- Implement certificate storage (flutter_secure_storage or bundled .p12 file)
- Configure HTTPS client (Dio) with client certificate for AEAT SOAP calls
- Document: how to obtain test certificates from AEAT, how to install production certificates
- **Acceptance:** Can establish authenticated TLS connection to AEAT sandbox endpoint

**SP6-6: Submission Queue Service**
- Create `lib/features/feature_invoice/data/services/aeat_submission_service.dart`
- SOAP client for AEAT endpoint (sandbox and production)
- Operations: submit(xml), getQueueStatus()
- Parses AEAT response: CSV (success) or error code (rejection)
- **Acceptance:** Can submit XML to AEAT sandbox and parse response

**SP6-7: Connectivity-Aware Queue Manager**
- Create `lib/features/feature_invoice/data/services/submission_queue_manager.dart`
- Monitors connectivity via `connectivity_plus`
- No internet → pause queue, resume on connectivity restored
- AEAT timeout → exponential backoff (30s, 1m, 5m, 15m, 1h), max 10 attempts
- AEAT validation error → flag as rejected, don't block queue
- Strict chronological order for submissions
- **Acceptance:** Queue pauses/resumes with connectivity, respects retry limits, maintains order

**SP6-8: SubmitInvoiceUseCase & Integration**
- Create `lib/features/feature_invoice/domain/usecases/submit_invoice_use_case.dart` (follows existing `UseCase<T, Params>` pattern)
- After invoice is issued and hashed, generate XML and add to pending_submissions queue
- Queue manager picks it up automatically when online
- **Acceptance:** Every new invoice automatically enters the submission pipeline. Use case follows project conventions.

**SP6-9: Sync Status Indicator Widget**
- Create `lib/features/feature_invoice/presentation/widgets/sync_status_indicator.dart`
- Visual indicator: green (all synced), orange (pending), red (failures)
- Show count of pending submissions
- Tap to see details (pending list with retry/dismiss options)
- Place in app bar or scaffold
- **Acceptance:** Indicator reflects real queue state, updates in real-time

**SP6-10: AEAT Environment Config**
- Environment switching via `--dart-define=AEAT_ENV=sandbox|production`
- Affects: QR base URL, SOAP endpoint
- Default: sandbox for debug builds, production for release
- **Acceptance:** Correct endpoints used per build flavor

**SP6-11: Manual Retry & Failed Submission UI**
- In sync status detail view: retry button for failed submissions
- After max retries: show as "requires attention" with error code
- Option to re-generate XML and resubmit
- **Acceptance:** User can manually intervene on stuck submissions

---

## Phase 2 — Multi-Device (Future)

---

### Epic 7: Device Keys, Cloud Sync & Cross-Device Verification

**Goal:** Multiple devices can operate independently and sync their invoice chains to a shared cloud mirror for unified reporting.

**Depends on:** All Phase 1 Epics complete

> **Note:** This Epic gets its own full brainstorming → spec → plan cycle when Phase 1 is shipped. Stories below are high-level placeholders for Jira backlog grooming only.

#### Stories (Placeholders)

**SP7-1: Device Key Pair Generation**
- Generate Ed25519 key pair on first launch
- Store private key securely (flutter_secure_storage)
- Public key available for registration

**SP7-2: Invoice Hash Signing**
- Sign each invoice hash with device private key
- Store signature alongside hash

**SP7-3: Cloud Mirror API Design**
- Design REST API for dumb mirror (receives signed chains, stores as-is)
- Tech choice: Firebase / Supabase / custom

**SP7-4: Sync Service**
- Background sync: push local invoices + events to cloud
- Pull other devices' chains for verification

**SP7-5: Cross-Device Chain Verification**
- Verify other devices' chains using their public keys
- Alert on any integrity failure

**SP7-6: Owner Dashboard**
- Unified invoice view across all devices
- Sales summaries, pending submissions

---

## Summary: Epic Dependency Graph

```
SP1 (Business Settings)
 └── SP2 (Invoice Numbering & Tax)
      └── SP3 (Hash Chain)
           ├── SP4 (QR & PDF)
           ├── SP5 (Rectificativas & Audit)
           └── SP6 (XML & AEAT Submission)
                └── SP7 (Multi-Device) [Phase 2]
```

## Estimation Guide (for Jira story points)

| Size | Stories | Description |
|------|---------|-------------|
| **S (1-2 pts)** | SP1-1, SP1-2, SP1-5, SP1-9, SP2-1, SP2-2, SP3-2, SP4-1, SP5-1, SP5-4, SP6-1, SP6-4, SP6-10 | Entity/table creation, DI wiring, config |
| **M (3-5 pts)** | SP1-3, SP1-4, SP1-8, SP2-3, SP2-4, SP2-5, SP2-9, SP3-1, SP3-3, SP3-4, SP3-6, SP3-8, SP4-3, SP4-4, SP5-2, SP5-3, SP5-5, SP5-8, SP6-2, SP6-9, SP6-11 | Service/use case with tests, UI page, migrations |
| **L (8 pts)** | SP1-6, SP1-7, SP2-6, SP2-7, SP2-8, SP3-5, SP3-7, SP4-2, SP4-5, SP4-6, SP5-6, SP5-7, SP6-3, SP6-5, SP6-6, SP6-7, SP6-8 | Complex use case integration, PDF template, queue manager, AEAT auth |

**Total Phase 1:** 51 stories across 6 Epics
**Total Phase 2:** 6 placeholder stories (to be refined later)
