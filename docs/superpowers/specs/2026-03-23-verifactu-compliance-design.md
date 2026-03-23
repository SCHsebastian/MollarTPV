# Verifactu Compliance — Master Architecture Design

**Date:** 2026-03-23
**Status:** Approved
**Scope:** Full Verifactu compliance for Mollar TPV, from local invoice generation to AEAT submission

---

## 1. Context & Problem

Spanish law (RD 1007/2023, Orden HAC/1177/2024) requires all POS/invoicing software to implement the Verifactu system by January 2027 (companies) / July 2027 (freelancers). This means:

- Every invoice must be part of an unbreakable SHA-256 hash chain
- Every ticket must include a QR code pointing to the AEAT verification URL
- Tax breakdowns (desglose) must be computed and stored per IVA rate
- Invoice data must be submitted to AEAT as structured XML via SOAP
- An append-only audit event log must track system lifecycle events
- Corrections/cancellations must generate new chained records, never modify existing ones

Mollar TPV is an offline-first, tablet-first POS for small businesses in Spain (hairdressers, cafes). The system must comply with Verifactu without compromising the speed and simplicity of the point of sale.

## 2. Key Architectural Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Operating mode | **Verifactu only** (immediate submission) | Simpler crypto (no XAdES signing per invoice), no certificate management. Small businesses benefit from delegating custody to AEAT. |
| Multi-device strategy | **One invoice series per device** | Each device maintains its own independent hash chain. Fully offline, zero coordination at sale time. Phase 2 adds cloud sync for unified reporting. |
| Business config | **One business per installation** | Target users (hairdressers, cafes) don't need multi-tenant. Simplifies settings to a singleton config. |
| Invoice types | **F1 + F2 from day one** | F2 (simplificada) for anonymous sales < 3,000€. F1 (completa) when client data available or amount > 3,000€. Legally required. |
| Client directory | **Local Drift table** | Returning clients can be picked from a searchable list. Manual entry also supported for one-off F1 invoices. |
| Server architecture | **No middle server** | TPV submits directly to AEAT. No data processor liability, no server infrastructure costs. Phase 2 cloud is a dumb mirror for sync only. |
| Retry strategy | **Connectivity-aware queue** | No internet → pause queue, resume on connectivity restored. AEAT timeout → exponential backoff. AEAT validation error → flag and alert, don't block queue. |

## 3. Sub-Project Decomposition

The implementation is split into 7 sub-projects (Jira Epics), built sequentially:

```
Phase 1 — Verifactu Compliance (single device)
├── SP1: Business Settings & Device Identity
├── SP2: Invoice Numbering, Tax Breakdown & Invoice Types
├── SP3: SHA-256 Hash Chain
├── SP4: QR Code & PDF Receipt
├── SP5: Rectificativas & Audit Log
└── SP6: XML Generation & AEAT Submission

Phase 2 — Multi-Device
└── SP7: Device Keys, Cloud Sync & Cross-Device Verification
```

Each sub-project gets its own detailed spec → plan → implementation cycle.

---

## 4. SP1 — Business Settings & Device Identity

### Business Config Entity (singleton)

| Field | Type | Notes |
|---|---|---|
| `nif` | String | Emitter's tax ID (NIF/CIF). Validated with check digit. |
| `nombreRazon` | String | Legal business name |
| `nombreComercial` | String? | Trade name (optional, commonly used) |
| `street` | String | Street address |
| `postalCode` | String | Postal code |
| `city` | String | City/town |
| `province` | String | Province |
| `countryCode` | String | Defaults to `ES` |
| `invoiceSeriesPrefix` | String | Single uppercase letter, unique per device (e.g., `A`). Max 26 devices. |
| `installationNumber` | String | Unique per device, required by AEAT `SistemaInformatico` block |
| `softwareId` | String | App identifier from declaración responsable (maps to XML `IdSistemaInformatico`) |
| `softwareVersion` | String | Current app version (maps to XML `Version`) |
| `softwareName` | String | Hardcoded `Mollar TPV` (maps to XML `NombreSistema`) |

### Client Entity

| Field | Type | Notes |
|---|---|---|
| `id` | String | UUID |
| `nif` | String | Client's NIF/NIE/CIF. Validated with check digit. |
| `name` | String | Full name or business name |
| `street` | String? | Optional |
| `postalCode` | String? | Optional |
| `city` | String? | Optional |
| `province` | String? | Optional |

### NIF/CIF/NIE Validation

Two-layer validation in `core/core_domain/validators/spanish_tax_id_validator.dart`:

**Layer 1 — Format regex (quick reject):**
- NIF (DNI): `^\d{8}[A-Z]$`
- NIE: `^[XYZ]\d{7,8}[A-Z]$`
- CIF: `^[ABCDEFGHJKLMNPQRSUVW]\d{7}[0-9A-J]$`

**Layer 2 — Control digit verification:**
- **NIF:** `letter = "TRWAGMYFPDXBNJZSQVHLCKE"[number % 23]`
- **NIE:** Replace X→0, Y→1, Z→2, then same algorithm as NIF
- **CIF:** Odd-position digits × 2 (subtract 9 if ≥10), sum even-position digits, control = `(10 - lastDigitOfSum) % 10`. Letter prefixes ABEH require numeric control, KPQS require letter control (`JABCDEFGHI`[digit]), others accept either.

### Settings Page

- First-launch onboarding: forces NIF + business name + series prefix before any sale can be made
- Settings screen accessible from app drawer to edit later
- Client management: searchable list with add/edit/delete

### Clean Architecture Location

- `core/core_domain/entities/` — `BusinessConfig`, `Client` (shared kernel, accessible by all features)
- `core/core_domain/validators/` — `SpanishTaxIdValidator`
- `core/core_domain/repositories/` — `ClientRepository` interface (shared, used by settings and checkout)
- `features/feature_settings/` — Full feature: business config CRUD, client CRUD (data/domain/presentation)
- `features/feature_invoice/` — Client picker widget reused from a shared widget in `core/core_presentation/` or `feature_settings` exports a picker widget. The checkout flow in `feature_pos` triggers the client picker when F1 is needed.

---

## 5. SP2 — Invoice Numbering, Tax Breakdown & Invoice Types

### Invoice Numbering

**Storage fields (separate components):**
- `seriesPrefix` — Single letter identifying the device (e.g., `A`)
- `sequentialNumber` — Auto-incremented integer, never reused (e.g., `1`, `2`, `3`)

**Display format:** `{SeriesPrefix}{Type}-{Sequential:06d}` → e.g., `AF2-000001`

**XML mapping (AEAT fields):**
- `NumSerie` = `seriesPrefix` (e.g., `A`)
- `NumFactura` = `sequentialNumber` as zero-padded string (e.g., `000001`)

The display format `AF2-000001` is derived at presentation time. The hash and XML use the raw component fields.

- Drift table `invoice_counters`: `series_prefix` (PK) + `last_number`
- Counter incremented inside the same transaction as invoice insertion (atomic)

### Invoice Types

| Type | Description | Client Required | Amount Limit |
|---|---|---|---|
| `F1` | Factura completa | Yes (NIF + name) | None |
| `F2` | Factura simplificada (ticket) | No | 3,000€ max |

- Stored as enum on Invoice entity
- If cart total > 3,000€, checkout UI blocks until client data is provided (forces F1)

### Tax Breakdown (Desglose)

Computed on invoice issuance, stored per IVA rate:

| Field | Type | Description |
|---|---|---|
| `ivaType` | IvaType | general, reducido, superreducido, exento |
| `baseImponible` | double | Total before tax for this rate |
| `cuotaIva` | double | Tax amount for this rate |
| `tipoImpositivo` | double | 21.0, 10.0, 4.0, 0.0 |

- Computed per tax-rate group from line item totals:
  - `lineTotal = unitPrice × quantity` (tax-inclusive total for a line)
  - `baseImponible = lineTotal / (1 + tipoImpositivo / 100)` — rounded to 2 decimals per group
  - `cuotaIva = lineTotal - baseImponible` — rounded to 2 decimals per group
  - **Example:** Haircut at €25.00 with 21% IVA → base = 25.00 / 1.21 = €20.66, cuota = €4.34
- Rounding: banker's rounding (round half to even) to 2 decimal places, applied per tax-rate group (not per line item)
- Stored in Drift table `invoice_tax_breakdowns` (one row per IVA rate per invoice)
- `totalAmount` (sum of all line totals) and `totalTax` (sum of all cuotaIva) stored as canonical values on the Invoice at issuance time (avoids floating-point drift between hash computation and display)
- This desglose goes into the XML and the hash — AEAT wants the breakdown, not raw line items

### Updated Invoice Entity

```
Invoice:
  id: String                        (UUID, internal)
  seriesPrefix: String              (e.g., "A")
  sequentialNumber: int             (e.g., 1)
  invoiceType: InvoiceType          (F1 or F2)
  clientId: String?                 (FK to Client, required for F1)
  lineItems: List<InvoiceLineItem>
  taxBreakdowns: List<TaxBreakdown>
  totalAmount: double               (canonical total, stored at issuance)
  totalTax: double                  (canonical total tax, stored at issuance)
  issuedAt: DateTime
  generatedAt: DateTime             (with timezone, for hash: FechaHoraHusoGenRegistro)
  status: InvoiceStatus
  currentHash: String               (from SP3)
  previousHash: String?             (from SP3)
  rectifiedInvoiceNumber: String?   (from SP5, original invoice being corrected)
  correctionType: CorrectionType?   (from SP5, R1 only for Phase 1)

  // Derived (not stored):
  displayNumber: String             (e.g., "AF2-000001")
```

**Invoice status lifecycle:**
- `issued` — Normal state after checkout
- `paid` — Payment confirmed
- `annulled` — This invoice has been cancelled via a Registro de Anulación (original record unchanged, a new linked record carries the cancellation)
- `corrected` — This invoice has been corrected via a Rectificativa (original record unchanged, a new linked record carries the correction)

Note: `draft` status removed — Verifactu invoices are only created at the moment of issuance. The cart (in-memory via CartBloc) serves as the draft.

**Migration note:** The existing `voidInvoice()` in `InvoiceRepositoryImpl` which directly mutates status to `cancelled` must be replaced in SP5 with a proper Registro de Anulación flow that creates a new hash-chained record.

---

## 6. SP3 — SHA-256 Hash Chain

### Hash Computation (per Orden HAC/1177/2024, Annex I)

**Registro de Facturación de Alta — field order and format:**

```
IDEmisorFactura={NIF}&NumSerieFactura={SeriesPrefix}&FechaExpedicionFactura={DD-MM-YYYY}&TipoFactura={F1|F2}&CuotaTotal={totalTax}&ImporteTotal={totalAmount}&Huella={previousHash}&FechaHoraHusoGenRegistro={ISO8601}
```

| # | Field Name | Source | Format |
|---|---|---|---|
| 1 | `IDEmisorFactura` | BusinessConfig.nif | String, as-is |
| 2 | `NumSerieFactura` | Invoice.seriesPrefix | String (e.g., `A`) |
| 3 | `FechaExpedicionFactura` | Invoice.issuedAt | `DD-MM-YYYY` |
| 4 | `TipoFactura` | Invoice.invoiceType | `F1` or `F2` |
| 5 | `CuotaTotal` | Invoice.totalTax | 2 decimal places, dot separator (e.g., `4.34`) |
| 6 | `ImporteTotal` | Invoice.totalAmount | 2 decimal places, dot separator (e.g., `25.00`) |
| 7 | `Huella` | Previous invoice's currentHash | 64-char hex, or empty string for first invoice |
| 8 | `FechaHoraHusoGenRegistro` | Invoice.generatedAt | ISO 8601 with timezone (e.g., `2027-01-15T19:20:30+01:00`) |

**Separator:** `&` (ampersand) between `fieldName=value` pairs
**Encoding:** UTF-8
**Output:** SHA-256 → 64-character lowercase hex string

**Normalization rules:**
- Amounts: always 2 decimal places with dot separator (matching XML output exactly)
- Dates: `DD-MM-YYYY` for `FechaExpedicionFactura`
- Timestamps: ISO 8601 with timezone for `FechaHoraHusoGenRegistro`
- Spaces in values are removed
- Empty fields: include field name with `=` but no value (e.g., `Huella=`)
- For amounts, the hash uses the same 2-decimal-place dot-separator format as the XML
- For dates, the hash uses `DD-MM-YYYY` per the AEAT hash specification, while the XML uses `YYYY-MM-DD` per the XSD schema — these intentionally differ
- Note: Hash field names (e.g., `NumSerieFactura`) differ from XML element names (e.g., `NumSerie`) — this is per the AEAT spec
- **Must-verify before SP3 implementation:** (1) Whether `NumSerieFactura` should contain only the series prefix or the full series+number identifier. (2) Whether hash output must be lowercase or uppercase hex. Consult `Veri-Factu_especificaciones_huella_hash_registros.pdf`.

**Registro de Facturación de Anulación — field order:**

```
IDEmisorFacturaAnulada={NIF}&NumSerieFacturaAnulada={SeriesPrefix}&FechaExpedicionFacturaAnulada={DD-MM-YYYY}&Huella={previousHash}&FechaHoraHusoGenRegistro={ISO8601}
```

Note: `Huella` here is the previous record's hash in the annulation chain (same chaining semantics as Alta records), **not** the hash of the invoice being annulled. The reference to the annulled invoice is via `IDEmisorFacturaAnulada` + `NumSerieFacturaAnulada` + `FechaExpedicionFacturaAnulada`.

**Registro de Evento — field order:**

```
NIF={NIF}&IDEvento={eventId}&IdSistemaInformatico={softwareId}&Version={version}&NumeroInstalacion={installationNumber}&TipoEvento={eventType}&HuellaEvento={previousEventHash}&FechaHoraHusoGenRegistro={ISO8601}
```

**Important:** The exact field list, order, and formatting MUST be verified against the official AEAT PDF specification (`Veri-Factu_especificaciones_huella_hash_registros.pdf`) during implementation of SP3. The above is based on publicly available documentation and may need minor adjustments.

### Hash Storage

Single source of truth: Drift table `invoice_hashes` (not duplicated on Invoice table).

| Column | Type | Notes |
|---|---|---|
| `invoiceId` | String (FK) | References invoice |
| `seriesPrefix` | String | Series this belongs to |
| `sequenceNumber` | int | Position in chain |
| `previousHash` | String? | Previous hash (null for first) |
| `currentHash` | String | This invoice's hash |
| `computedAt` | DateTime | When computed |

The Invoice entity exposes `currentHash` and `previousHash` as joined/computed fields from `invoice_hashes`, not as stored columns on the `invoices` table.

### Hash Service

`core/core_domain/services/invoice_hash_service.dart`

- Pure function: invoice data + previous hash → new hash
- No side effects, deterministic, unit-testable
- Uses the `crypto` package (already in pubspec)

### Chain Verification

`VerifyHashChainUseCase` walks the full chain for a series, recomputes each hash, and confirms integrity:
- Run on app startup
- Run before AEAT submission
- If chain broken → alert user, log audit event (`hashChainBreakDetected`)

---

## 7. SP4 — QR Code & PDF Receipt

### QR Code Content

AEAT verification URL:

```
https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?
  nif={NIF}&
  numserie={SeriesPrefix}&
  numero={SequentialNumber}&
  importe={TotalAmount}&
  fecha={DD-MM-YYYY}
```

- `importe` with two decimals, dot separator (e.g., `45.50`)
- `fecha` in DD-MM-YYYY format (note: different from hash which uses YYYY-MM-DD)
- Production URL differs from sandbox — stored in app config

### QR Specifications

| Parameter | Value | Note |
|---|---|---|
| Size | 30-40mm on paper | Proportional on screen |
| Standard | ISO/IEC 18004:2015 | |
| Error correction | Level M (Medium) | Handles smudged/wrinkled tickets |
| Quiet zone | Min 2mm | Whitespace around QR |

Generated with `qr_flutter` (already in pubspec).

### PDF Receipt Template (58mm/80mm thermal)

```
┌──────────────────────────┐
│   {Business Name}        │
│   {Address}              │
│   NIF: {NIF}             │
│──────────────────────────│
│   Factura: {AF2-000001}  │
│   Fecha: {DD/MM/YYYY}    │
│   Hora: {HH:MM:SS}       │
│──────────────────────────│
│   {Product}    x{Qty}    │
│              €{Price}    │
│   ...                    │
│──────────────────────────│
│   Base 21%:  €{base}     │
│   IVA 21%:   €{cuota}    │
│   Base 10%:  €{base}     │
│   IVA 10%:   €{cuota}    │
│──────────────────────────│
│   TOTAL:     €{total}    │
│──────────────────────────│
│       ┌──────────┐       │
│       │  QR CODE │       │
│       │  30x30mm │       │
│       └──────────┘       │
│  VERI*FACTU              │
│  Factura verificable en  │
│  la sede electrónica     │
│  de la AEAT              │
└──────────────────────────┘
```

### Implementation Location

- QR service: `core/core_domain/services/invoice_qr_service.dart` — pure function: invoice data → QR URL string
- PDF template: `features/feature_invoice/presentation/widgets/receipt_template.dart`
- Print use case: `features/feature_invoice/domain/usecases/print_invoice_use_case.dart`
- Uses `printing` package (already in pubspec)
- PDF stored locally for reprint, shown in invoice detail page
- Print triggered automatically on checkout, reprint from invoice detail

---

## 8. SP5 — Rectificativas & Audit Log

### Corrective Invoices (Facturas Rectificativas)

Once issued, invoices are **never modified or deleted**. Corrections always create new records in the chain.

**Two scenarios:**

1. **Immediate cancellation** (error at POS): Generate a Registro de Anulación referencing the original invoice. New hash-chained record.
2. **Later correction** (refund days later): Issue a Factura Rectificativa (type R1-R5) with negative amounts, referencing the original's `invoiceNumber`.

**New fields on Invoice:** (already included in updated Invoice entity in SP2)
- `rectifiedInvoiceNumber` — Original invoice being corrected
- `correctionType` — **R1 only for Phase 1** (factura rectificativa por diferencias). R2-R5 are for complex scenarios (sustitución, concurso, etc.) that don't apply to hairdressers/cafes. Add later if needed.

### Audit Event Log

Hash-chained event log, separate chain from invoices. Events logged automatically without cashier intervention.

**EventLog Entity:**

| Field | Type | Notes |
|---|---|---|
| `id` | String | UUID |
| `eventType` | EventType | Enum (see below) |
| `timestamp` | DateTime | When event occurred |
| `details` | String | Additional context |
| `previousHash` | String? | Previous event's hash |
| `currentHash` | String | This event's hash |

**Required event types:**
- `appStarted` — App opened
- `appClosed` — App closed / backgrounded
- `invoiceIssued` — Invoice generated (reference to invoice)
- `invoiceCorrected` — Rectificativa issued (reference to both invoices)
- `hashChainBreakDetected` — Integrity alert
- `backupCreated` — Data exported
- `backupRestored` — Data restored from backup
- `dataExported` — Records exported for accountant/inspector

**Operational summary:** Every 6 hours of continuous operation, the app generates a summary event (invoice count, total amount, chain status). Also generated on controlled app close.

**Event log hash formula** (per AEAT spec, see Registro de Evento in SP3):
```
NIF={NIF}&IDEvento={eventId}&IdSistemaInformatico={softwareId}&Version={version}&NumeroInstalacion={installationNumber}&TipoEvento={eventType}&HuellaEvento={previousEventHash}&FechaHoraHusoGenRegistro={ISO8601}
```
Same separator (`&`), encoding (UTF-8), and normalization rules as invoice hashes.

**Drift table `event_logs`:**
- Same hash-chaining mechanism as invoices (independent chain)
- Append-only, never deleted

### Clock Manipulation Detection

If `DateTime.now()` is earlier than the last issued invoice's `generatedAt`, the app must:
1. Block invoice issuance
2. Log a `hashChainBreakDetected` event
3. Show an alert to the user explaining the device clock appears incorrect

This prevents invoices with dates before already-issued invoices, which would break chronological ordering.

### Implementation Location

- `core/core_domain/entities/event_log.dart`
- `core/core_domain/services/event_log_service.dart` — logs events, computes chain
- Triggered by `AppLifecycleListener` and invoice blocs

---

## 9. SP6 — XML Generation & AEAT Submission

### XML Format

SIF-GE schema defined by AEAT. Each invoice generates a Registro de Facturación de Alta (RFA):

```xml
<RegFactuSistemaFacturacion>
  <Cabecera>
    <IDVersion>1.0</IDVersion>
    <ObligadoEmision>
      <NombreRazon>{Business Name}</NombreRazon>
      <NIF>{NIF}</NIF>
    </ObligadoEmision>
  </Cabecera>
  <RegistroFactura>
    <IDFactura>
      <NumSerie>{SeriesPrefix}</NumSerie>
      <NumFactura>{SequentialNumber}</NumFactura>
      <FechaExpedicionFactura>{YYYY-MM-DD}</FechaExpedicionFactura>
    </IDFactura>
    <TipoFactura>{F1|F2}</TipoFactura>
    <Desglose>
      <DetalleDesglose>
        <TipoImpositivo>{21.00}</TipoImpositivo>
        <BaseImponible>{base}</BaseImponible>
        <CuotaRepercutida>{cuota}</CuotaRepercutida>
      </DetalleDesglose>
    </Desglose>
    <Encadenamiento>
      <HuellaAnterior>{previousHash}</HuellaAnterior>
    </Encadenamiento>
    <HuellaRegistro>{currentHash}</HuellaRegistro>
    <SistemaInformatico>
      <NombreSistema>Mollar TPV</NombreSistema>
      <IdSistemaInformatico>{softwareId}</IdSistemaInformatico>
      <Version>{softwareVersion}</Version>
      <NumeroInstalacion>{installationNumber}</NumeroInstalacion>
    </SistemaInformatico>
  </RegistroFactura>
</RegFactuSistemaFacturacion>
```

### Submission Flow

1. Invoice issued → XML generated → stored in `pending_submissions` table
2. Background service monitors connectivity
3. When online → sends XML via HTTPS/SOAP to AEAT endpoint
4. AEAT returns CSV (acuse de recibo) → stored on the invoice record
5. If fails → stays in queue with appropriate retry behavior

### Submission Queue (Drift table `pending_submissions`)

| Column | Type | Notes |
|---|---|---|
| `id` | String | UUID |
| `invoiceId` | String (FK) | References invoice |
| `xmlContent` | String | Full XML payload |
| `status` | Enum | pending, sent, failed, acknowledged, rejected |
| `attempts` | int | Number of retry attempts |
| `lastAttemptAt` | DateTime? | Last attempt timestamp |
| `aeatCsv` | String? | AEAT response ID |
| `errorCode` | String? | AEAT error code if rejected |

### Connectivity-Aware Retry Logic

| Scenario | Behavior |
|---|---|
| **No internet** | Pause queue entirely. Resume immediately when connectivity restored. |
| **AEAT timeout / server error** | Exponential backoff: 30s → 1m → 5m → 15m → 1h. Max 10 attempts, then flag as `failed`. |
| **AEAT validation error** (bad XML, wrong NIF) | Stop retrying that submission. Flag as `rejected`. Alert user. Don't block rest of queue. |
| **AEAT accepted** | Mark `acknowledged`. Store CSV response ID. |
| **Max retries exceeded** | Flag as `failed`. Show in UI as requiring manual intervention (retry button or edit and resubmit). |

- Submissions sent in **strict chronological order** (AEAT requires hash chain order)
- Visual indicator in app: green (all synced), orange (pending), red (failures)
- Uses `connectivity_plus` package for network state monitoring

### AEAT Environment Switching

| Environment | QR Base URL | SOAP Endpoint |
|---|---|---|
| Sandbox | `https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR` | AEAT sandbox WSDL |
| Production | `https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR` | AEAT production WSDL |

Controlled via build flavor (`--dart-define=AEAT_ENV=sandbox|production`). Default: sandbox during development, production for release builds.

### XML Completeness Note

The XML example in this spec is simplified. The full XML schema includes additional required elements: `Destinatario` (for F1), `ClaveRegimenEspecialOTranscendencia`, `FechaHoraHusoGenRegistro`, `TipoHuella` (hash algorithm identifier), and the SOAP envelope. The complete XML structure will be defined in the SP6 detailed spec, referencing the official AEAT XSD schemas.

### Implementation Location

- `features/feature_invoice/data/services/xml_generation_service.dart` — builds XML string
- `features/feature_invoice/data/services/aeat_submission_service.dart` — SOAP client
- `features/feature_invoice/domain/usecases/submit_invoice_use_case.dart`
- `features/feature_invoice/presentation/widgets/sync_status_indicator.dart`

---

## 10. SP7 — Multi-Device Sync (Phase 2)

Phase 2 — designed at high level only. Gets its own full brainstorming cycle when Phase 1 is complete.

### Device Identity

- On first launch, device generates a unique key pair (RSA or Ed25519)
- Public key registered with cloud service
- Each invoice hash signed with device's private key before syncing

### Cloud Mirror

- Receives signed invoices + event logs from each device
- Stores as-is, never modifies (dumb storage)
- Provides read API for other devices and owner dashboard
- Tech choice deferred (Firebase, Supabase, or custom API)

### Cross-Device Verification

- Any device can pull another device's chain and verify:
  1. Hashes are sequential and unbroken
  2. Signatures match the device's public key
- If verification fails → alert owner

### Owner Dashboard (optional)

- Unified view of all invoices across all devices
- Daily/weekly/monthly sales totals
- Pending AEAT submissions across devices

---

## 11. New Dependencies

| Package | Purpose | Phase |
|---|---|---|
| `connectivity_plus` | Network state monitoring for submission queue | SP6 |
| `xml` | XML generation for AEAT submission | SP6 |

All other needed packages (`crypto`, `qr_flutter`, `printing`, `path_provider`) are already in pubspec.

## 12. Database Migration Plan

New Drift tables required (added incrementally per sub-project):

- SP1: `business_config`, `clients`
- SP2: `invoice_counters`, `invoice_tax_breakdowns` + alter `invoices` (add `seriesPrefix`, `sequentialNumber`, `invoiceType`, `clientId`, `totalAmount`, `totalTax`, `generatedAt`)
- SP3: `invoice_hashes` (hash storage is in this table only, not on `invoices`)
- SP5: `event_logs` + alter `invoices` (add `rectifiedInvoiceNumber`, `correctionType`)
- SP6: `pending_submissions`

Each sub-project increments the Drift schema version with appropriate migration logic.
