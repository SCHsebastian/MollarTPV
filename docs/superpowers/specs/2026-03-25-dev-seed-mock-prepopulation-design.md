# Dev Seed — Mock Pre-Population

**Date:** 2026-03-25
**Status:** Approved
**Branch:** `feat/sp4-qr-pdf-receipt` (current)

## Problem

Every time the DB is wiped (destructive migrations during dev), the developer must manually enter BusinessConfig, create categories, products, and clients before the POS is usable. This slows down development and makes demoing the app tedious.

## Solution

A dev-only seed screen shown on first launch (when no BusinessConfig exists) that lets the developer populate the app with sample data from bundled JSON templates or a custom JSON file.

## Requirements

- Dev environment only — never visible in production
- Shows once, on first launch when DB is empty (no BusinessConfig)
- Three seeding strategies: template selection, JSON file import, or skip
- After seeding, navigates to normal app flow (POS)
- "Skip" navigates to normal onboarding (`/settings/business`)
- Seeds through domain repositories (not DAOs directly)

## JSON Seed Format

A single schema shared by templates and custom imports:

```json
{
  "templateName": "Peluquería Demo",
  "businessConfig": {
    "nif": "12345678Z",
    "nombreRazon": "Peluquería Demo S.L.",
    "nombreComercial": "Peluquería Demo",
    "street": "Calle Mayor 1",
    "postalCode": "07001",
    "city": "Palma",
    "province": "Illes Balears",
    "invoiceSeriesPrefix": "AF2",
    "installationNumber": "DEV-001",
    "softwareId": "MOLLAR-DEV",
    "softwareVersion": "0.1.0"
  },
  "categories": [
    { "id": "cat-1", "name": "Cortes", "color": 4290145660 }
  ],
  "products": [
    {
      "id": "prod-1",
      "name": "Corte caballero",
      "ticketName": "Corte cab.",
      "pvp": 15.00,
      "ivaType": "general",
      "categoryId": "cat-1"
    }
  ],
  "clients": [
    {
      "id": "cli-1",
      "nif": "87654321X",
      "name": "Cliente Demo"
    }
  ]
}
```

**Rules:**
- `businessConfig` is required. All other sections (`categories`, `products`, `clients`) are optional arrays.
- IDs are strings (short readable IDs for seeds, UUIDs in production).
- `ivaType` uses the actual enum names: `general`, `reducido`, `superreducido`, `exento`.
- `SeedParser` must validate NIFs through `SpanishTaxId.parse()` and return `Left(Failure)` if invalid.
- Optional entity fields default to `null` when omitted. Fields with `@Default` values (e.g., `countryCode` → `'ES'`, `softwareName` → `'Mollar TPV'`) use those defaults when absent from JSON.
- No invoice seeding — invoices must go through the proper hash chain flow.

## Routing & Screen Flow

```
App starts → Is dev mode? → Is DB empty (no BusinessConfig)?
  ├─ Yes + Yes → Redirect to /dev-seed
  ├─ Yes + No  → Normal flow (POS)
  └─ No (prod) → Normal onboarding flow as-is
```

- `/dev-seed` route only registered when `AppEnvironment == dev`.
- The existing `OnboardingGuard` is extended: in dev mode, when `isConfigured == false`, redirect to `/dev-seed` instead of `/settings/business`.
- After successful seeding, the Bloc calls `OnboardingGuard.markConfigured()` (same pattern as `BusinessSettingsBloc`) so GoRouter re-evaluates and stops redirecting.
- The redirect logic must exempt `/dev-seed` route: `if (!guard.isConfigured && !onSettings && !onDevSeed) { return isDevMode ? '/dev-seed' : '/settings/business'; }`
- The router accesses the environment via `sl<EnvironmentConfig>().environment`.

## Screen Layout

```
┌─────────────────────────────────┐
│         Dev Seed Setup          │
│                                 │
│  ── Templates ──────────────    │
│  [ Peluquería Demo        ]     │
│  [ Cafetería Demo         ]     │
│  [ Mix Demo               ]     │
│                                 │
│  ── Custom ─────────────────    │
│  [ Import from JSON       ]     │
│                                 │
│  ── Or ─────────────────────    │
│  [ Skip → Empty app       ]    │
│                                 │
└─────────────────────────────────┘
```

- **Template button:** tap → seed from bundled JSON asset → navigate to `/` (POS)
- **Import JSON:** opens file picker → parse → seed → navigate to `/`
- **Skip:** navigates to `/settings/business` (normal onboarding)
- Loading indicator while seeding (simulates "API call" feel)

## Architecture & New Files

```
app/
├── assets/
│   └── seeds/
│       ├── peluqueria_demo.json
│       ├── cafeteria_demo.json
│       └── mix_demo.json
├── lib/src/
│   └── dev/
│       ├── seed_data.dart          — SeedData model (plain Dart class, const constructor)
│       ├── seed_parser.dart        — JSON string → Either<Failure, SeedData>
│       ├── seed_service.dart       — Orchestrates seeding via repositories
│       ├── dev_seed_page.dart      — The UI screen
│       └── dev_seed_bloc.dart      — State management (Events/States)
```

### Component Responsibilities

**`SeedData`** — Plain immutable Dart class with `const` constructor (no Freezed, avoids adding build_runner to `app/` for a dev-only model):
- `templateName: String`
- `businessConfig: BusinessConfig`
- `categories: List<Category>`
- `products: List<Product>`
- `clients: List<Client>`

**`SeedParser`** — Pure function, no dependencies:
- `Either<Failure, SeedData> parse(String jsonString)`
- Validates required fields, maps JSON to domain entities
- Easy to unit test

**`SeedService`** — Receives repositories via DI:
- `Future<Either<Failure, Unit>> seed(SeedData data)`
- Calls repositories in order:
  1. `BusinessConfigRepository.saveConfig(data.businessConfig)`
  2. `CategoryRepository.createCategory(...)` for each category
  3. `ProductRepository.createProduct(...)` for each product
  4. `ClientRepository.createClient(...)` for each client

**`DevSeedBloc`** — Simple state machine:
- Events: `TemplateSeedRequested(String assetPath)`, `JsonImportRequested`, `SkipRequested`
- States: `DevSeedInitial`, `DevSeedLoading`, `DevSeedSuccess`, `DevSeedError(String message)`

### Seeding Flow (Internal)

1. User taps template → Bloc receives `TemplateSeedRequested`
2. Bloc loads JSON from asset bundle via `rootBundle.loadString()`
3. `SeedParser.parse(json)` → `Either<Failure, SeedData>`
4. On success → `SeedService.seed(seedData)` → calls repositories in order
5. On success → emit `DevSeedSuccess` → screen navigates to `/`
6. On error → emit `DevSeedError` → snackbar with message

## Bundled Templates

Three JSON files representing different business types:

1. **`peluqueria_demo.json`** — Hair salon: ~4 categories (Cortes, Coloración, Tratamientos, Productos), ~12 products, 2 clients
2. **`cafeteria_demo.json`** — Cafe/bar: ~4 categories (Cafés, Bebidas, Tapas, Postres), ~12 products, 2 clients
3. **`mix_demo.json`** — Generic mix: ~5 categories from both domains, ~15 products, 3 clients

All use realistic Spanish business data with valid NIF formats.

## Error Handling

- **Malformed JSON:** `SeedParser` returns `Left(Failure)`, screen shows snackbar.
- **Partial seed failure:** `BusinessConfigRepository.saveConfig` is an upsert (safe to retry). Category/Product/Client creates would fail on duplicate IDs on retry, so `SeedService` should catch and ignore "already exists" errors on retry, or simply let the user skip to manual onboarding.
- **File picker cancelled:** No-op, stay on screen.
- Screen only appears when DB is empty (no BusinessConfig), so first attempt has no duplicate concerns.

## Testing Strategy

- **`SeedParser`** — Unit tests with valid/invalid JSON (in `app/test/src/dev/`)
- **`SeedService`** — Unit test with mocked repositories, verify correct call order and error propagation
- **No widget tests** for the dev seed screen (dev-only, not worth maintenance)

## DI Registration

In `app/lib/src/di/injection.dart`, register `SeedParser`, `SeedService`, and `DevSeedBloc` only when `config.environment == AppEnvironment.dev`.

## Out of Scope

- Invoice seeding (must use hash chain flow)
- Production visibility
- Data export/backup (potential future use of the JSON format)
- Image assets for products/categories
