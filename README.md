# Mollar TPV

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.11%2B-02569B?logo=flutter)](https://flutter.dev)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](#contributing)

Multi-platform Point of Sale system for small businesses in Spain. Tablet-first, offline-first, compliant with the Spanish **Veri\*factu** law (2027).

> **Open source & free to use.** Licensed under [MIT](LICENSE) — you may use, copy, modify, sell, and redistribute this software for any purpose, commercial or not. The only condition is keeping the attribution notice (see [License](#license)).

## Requirements

- Flutter SDK >= 3.11.0
- Dart SDK >= 3.11.0
- [Melos](https://melos.invertase.dev/) (`dart pub global activate melos`)
- Xcode (for macOS/iOS builds)
- Chrome (for web builds)

## Getting Started

```bash
# 1. Clone and enter the project
git clone https://github.com/SCHsebastian/MollarTPV.git
cd MollarTPV

# 2. Bootstrap the monorepo (resolves all workspace dependencies)
melos bootstrap

# 3. Run code generation (Drift, Freezed)
melos run generate

# 4. Launch the app in dev mode
cd app
flutter run -t lib/main_dev.dart
```

## Quick Launch (macOS)

```bash
./launch.sh
```

## Project Structure

```
mollar_tpv/
  app/                          # Runnable Flutter app (DI, router, database assembly)
  core/
    mollar_core/                # Cross-cutting types (Failure, UseCase, IvaType, SpanishTaxId)
    mollar_catalog_domain/      # Product, Category, Complement entities + repository interfaces
    mollar_client_domain/       # Client entity + repository interface
    mollar_business_domain/     # BusinessConfig entity + repository interface
    mollar_invoice_domain/      # Invoice entity, use cases, repository interface
    mollar_device_domain/       # Device entity for multi-device sync
    mollar_design_system/       # UI kit (atoms, molecules, organisms, theme)
    mollar_l10n/                # Localization (ES, EN, CA)
  features/
    feature_catalog/            # Product & category management + complements CRUD
    feature_client/             # Client management
    feature_invoice/            # Invoice management, AEAT submission, PDF export
    feature_pos/                # POS main screen (cart, checkout, complements, ad-hoc items)
    feature_settings/           # Business settings
  libraries/
    mollar_network/             # Dio HTTP client config
    mollar_sync/                # LAN multi-device sync (hub election, mDNS)
```

## Architecture

- **Clean Architecture + DDD** with strict layer separation
- **State Management:** `flutter_bloc` (Events, States, Blocs)
- **Routing:** `go_router` with URI paths
- **Local Database:** `drift` (SQLite) for offline-first relational data
- **Functional Programming:** `fpdart` for `Either<Failure, Success>` in use cases
- **DI:** `get_it` service locator

### Dependency Rules

```
app        -> all features, all core, all libraries
features/* -> core/*, libraries/*
core/*     -> libraries/*
libraries/* -> external deps only
features/* -> features/*  (NEVER, except feature_pos -> feature_catalog tech debt)
```

## Melos Commands

```bash
melos run analyze     # Static analysis across all packages
melos run test        # Run all tests
melos run generate    # build_runner (Drift, Freezed codegen)
melos run format      # Format all code
melos bootstrap       # Resolve workspace dependencies
```

## Environments

| Entry Point | Environment | Usage |
|-------------|------------|-------|
| `lib/main_dev.dart` | Development | Dev seed data, sandbox endpoints |
| `lib/main_stage.dart` | Staging | Staging server |
| `lib/main_pre.dart` | Pre-production | Pre-prod validation |
| `lib/main_pro.dart` | Production | Live AEAT endpoints |
| `lib/main.dart` | Default | Default entry |

## Localization

Localization uses a CSV source file at `core/mollar_l10n/l10n/strings.csv`. To add/modify keys:

```bash
# 1. Edit the CSV
# 2. Regenerate ARB files
cd core/mollar_l10n && dart run tools/csv_to_arb.dart

# 3. Regenerate Dart l10n code
flutter gen-l10n
```

Supported locales: Spanish (es), English (en), Catalan (ca).

## Tech Stack

| Layer | Technology |
|-------|-----------|
| UI Framework | Flutter 3.11+ |
| State Management | flutter_bloc |
| Navigation | go_router |
| Database | drift (SQLite) |
| FP | fpdart |
| DI | get_it |
| Serialization | freezed + json_serializable |
| Networking | dio |
| Testing | flutter_test, bloc_test, mocktail |
| Monorepo | melos |

## Contributing

Contributions are welcome — anyone is free to fork, edit, and reuse this project as they wish. To propose changes:

1. Fork the repository and create a branch (`git checkout -b my-change`).
2. Run `melos run analyze` and `melos run test` before committing.
3. Open a pull request describing the change.

There are no restrictions on what you build from this code (see [License](#license)).

## License

Released under the **[MIT License](LICENSE)**.

You may use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of this software — for any purpose, commercial or non-commercial — with no royalties or permission required. The **only** condition is that the copyright/attribution notice below is preserved in copies or substantial portions of the software:

> Copyright (c) 2026 Sebastián Cardona Henao — [chsumiapps.com](https://chsumiapps.com)

The software is provided "as is", without warranty of any kind.
