# Catalog Feature — Design Spec

**Date:** 2026-03-22
**Status:** Approved
**Feature:** Product and Category management for PalmaPOS

## Overview

A catalog management feature for the POS system that allows small business owners to create and manage products and categories. Categories provide color-coded grouping for the POS sales grid. Products represent sellable items with pricing, tax type, and optional barcode identification.

This spec also includes removing `customerName` from invoices (simplified invoices only) and updating `InvoiceLineItem` to reference products with snapshot data.

## Decisions Log

| Decision | Choice | Rationale |
|---|---|---|
| Product identification | Barcode only (optional) | Target users (hairdressers, cafes) rarely have RFID/NFC/QR hardware. Add later when needed. |
| IVA types | Fixed enum (4 Spanish tax rates) | Set by law, rarely changes. Avoids user misconfiguration (legal risk). |
| Category structure | Flat list | Small businesses have 5-15 categories. Nesting adds UI complexity with little payoff. |
| Invoice ↔ Product link | Snapshot + reference (option C) | `productId` enables reporting; snapshot fields ensure invoice immutability for Veri*factu. |
| Customer name on invoices | Removed | Simplified invoices (< €400) don't require it. Speeds up checkout, reduces GDPR surface. |
| Category color purpose | POS grid color-coding | Visual product grouping on tablet sales screen for fast product finding. |
| Image storage | Relative path (e.g., `catalog/products/{uuid}.jpg`) | Device-independent. Resolved at runtime by `ImageService`. Portable across devices on sync. |
| BLoC architecture | Separate CategoryBloc + ProductBloc | Clear separation of responsibility. Coordinated at page level. |
| Entities placement | `core/core_domain/` | Product and Category are shared kernel — needed by POS, invoice, reporting features. |
| Repository interfaces placement | `core/core_domain/` | Other features need read access via DI without importing `feature_catalog`. |
| Category deletion | User chooses: orphan products OR cascade delete | Confirmation dialog with two options per deletion. |
| ticketName | Optional in form, defaults to product name | Use case copies `name` → `ticketName` if left empty. DB field always populated for receipt printing. |
| Default IVA type | Hardcoded `general` for now | Future settings page will provide a configurable default. |
| DB migration | Destructive (dev phase) | No production users yet. Proper migrations added before launch. |

## Domain Entities

### IvaType Enum (shared — `core/core_domain/enums/`)

```dart
enum IvaType {
  general,       // 21%
  reducido,      // 10%
  superreducido, // 4%
  exento,        // 0%
}
```

Each value exposes a `rate` getter returning the percentage as a `double`.

### Category (`core/core_domain/entities/`)

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | UUID, generated at creation |
| `name` | `String` | Required, non-empty |
| `color` | `int` | ARGB hex value (Flutter `Color.value`) |
| `imagePath` | `String?` | Optional, relative path resolved by `ImageService` |

### Product (`core/core_domain/entities/`)

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | UUID, generated at creation |
| `name` | `String` | Required, non-empty. Full name for catalog UI |
| `ticketName` | `String` | Short name for receipts. If not provided, defaults to `name` |
| `pvp` | `double` | Price including tax (Precio de Venta al Público). Must be > 0 |
| `ivaType` | `IvaType` | Required. Defaults to `general` (future: configurable via settings) |
| `categoryId` | `String?` | Optional FK → Category |
| `imagePath` | `String?` | Optional, relative path |
| `barcode` | `String?` | Optional, unique if provided |

### Updated Invoice (`feature_invoice/domain/entities/`)

- **Remove** `customerName` field from `Invoice`

### Updated InvoiceLineItem (`feature_invoice/domain/entities/`)

| Field | Type | Notes |
|---|---|---|
| `productId` | `String?` | FK → Product. Nullable for future manual/ad-hoc items |
| `description` | `String` | Snapshot of `ticketName` at sale time |
| `quantity` | `int` | |
| `unitPrice` | `double` | Snapshot of `pvp` at sale time |
| `ivaType` | `IvaType` | Snapshot of IVA at sale time |

**Tax semantics:** `unitPrice` is snapshotted from `Product.pvp` which is tax-inclusive. Therefore `totalPrice` (`quantity * unitPrice`) and `Invoice.totalAmount` remain tax-inclusive sums. The `ivaType` snapshot is stored for tax reporting and Veri*factu compliance — it allows decomposing the tax-inclusive total into base + tax when needed, but the line item arithmetic stays simple.

## Repository Interfaces (core/core_domain/repositories/)

### CategoryRepository

```
Future<Either<Failure, List<Category>>> getCategories()
Future<Either<Failure, Category>> getCategoryById(String id)
Future<Either<Failure, Category>> createCategory(Category category)
Future<Either<Failure, Category>> updateCategory(Category category)
Future<Either<Failure, Unit>> deleteCategory(String id, {required bool deleteProducts})
```

`deleteCategory` with `deleteProducts: true` cascade-deletes all products in the category. With `deleteProducts: false`, it sets `categoryId = null` on those products.

### ProductRepository

```
Future<Either<Failure, List<Product>>> getProducts({String? categoryId})
Future<Either<Failure, Product>> getProductById(String id)
Future<Either<Failure, Product?>> getProductByBarcode(String barcode)
Future<Either<Failure, Product>> createProduct(Product product)
Future<Either<Failure, Product>> updateProduct(Product product)
Future<Either<Failure, Unit>> deleteProduct(String id)
```

`getProducts` optionally filters by `categoryId`. Passing `null` returns all products.

## File Structure

### New files in `core/`

```
lib/core/
├── core_domain/
│   ├── entities/
│   │   ├── category.dart
│   │   └── product.dart
│   ├── enums/
│   │   └── iva_type.dart
│   └── repositories/
│       ├── category_repository.dart
│       └── product_repository.dart
└── core_data/
    └── services/
        └── image_service.dart
```

### New files in `feature_catalog/`

```
lib/features/feature_catalog/
├── di/
│   └── catalog_injection.dart
├── domain/
│   └── usecases/
│       ├── create_category_use_case.dart
│       ├── update_category_use_case.dart
│       ├── delete_category_use_case.dart
│       ├── get_categories_use_case.dart
│       ├── create_product_use_case.dart
│       ├── update_product_use_case.dart
│       ├── delete_product_use_case.dart
│       ├── get_products_use_case.dart
│       └── get_product_by_barcode_use_case.dart
├── data/
│   ├── tables/
│   │   └── catalog_tables.dart
│   ├── datasources/
│   │   ├── category_dao.dart
│   │   └── product_dao.dart
│   └── repositories/
│       ├── category_repository_impl.dart
│       └── product_repository_impl.dart
├── presentation/
│   ├── bloc/
│   │   ├── category_bloc.dart
│   │   ├── category_event.dart
│   │   ├── category_state.dart
│   │   ├── product_bloc.dart
│   │   ├── product_event.dart
│   │   └── product_state.dart
│   └── pages/
│       └── catalog_page.dart
└── routes/
    └── catalog_routes.dart
```

### Modified existing files

| File | Change |
|---|---|
| `core/core_data/database/app_database.dart` | Add catalog tables + DAOs to `@DriftDatabase` |
| `app/di/injection.dart` | Call `registerCatalogFeature(sl)` |
| `app/router/app_router.dart` | Add `CatalogRoutes.routes` |
| `feature_invoice/domain/entities/invoice.dart` | Remove `customerName` from `Invoice`, add `productId?` + `ivaType` to `InvoiceLineItem` |
| `feature_invoice/domain/repositories/invoice_repository.dart` | Remove `customerName` from `issueInvoice` method signature, add `ivaType` param |
| `feature_invoice/domain/usecases/issue_invoice_use_case.dart` | Remove `customerName` from `IssueInvoiceParams`, add `ivaType` |
| `feature_invoice/data/tables/invoice_tables.dart` | Remove `customerName` column, add `productId` + `ivaType` columns to line items |
| `feature_invoice/data/datasources/invoice_dao.dart` | Update queries for new schema |
| `feature_invoice/data/repositories/invoice_repository_impl.dart` | Remove `customerName` mapping, add `productId` + `ivaType` mapping |
| `feature_invoice/presentation/bloc/invoice_event.dart` | Remove `customerName` from events |
| `feature_invoice/presentation/bloc/invoice_state.dart` | Update states if needed |
| `feature_invoice/presentation/bloc/invoice_bloc.dart` | Update event handling for removed field |
| `feature_invoice/presentation/pages/issue_invoice_page.dart` | Remove customer name form field |
| `feature_invoice/presentation/pages/issue_invoice_page_preview.dart` | Update fake repository and preview constructor to remove `customerName` |

## Use Cases

All use cases extend `UseCase<Output, Params>` and return `Future<Either<Failure, T>>`.

| Use Case | Business Logic |
|---|---|
| `CreateCategoryUseCase` | Validates name non-empty. Delegates to repository. |
| `UpdateCategoryUseCase` | Validates name non-empty. Delegates to repository. |
| `DeleteCategoryUseCase` | Receives `deleteProducts` flag. Delegates to repository. |
| `GetCategoriesUseCase` | Passthrough to repository. |
| `CreateProductUseCase` | Validates name non-empty, PVP > 0. If `ticketName` empty, copies `name`. Validates barcode uniqueness if provided. |
| `UpdateProductUseCase` | Same validations as create. If `ticketName` empty, copies `name`. |
| `DeleteProductUseCase` | Passthrough to repository. |
| `GetProductsUseCase` | Accepts optional `categoryId` filter. Delegates to repository. |
| `GetProductByBarcodeUseCase` | Passthrough to repository. |

## BLoC Design

### CategoryBloc

**Events:**
- `CategoriesLoadRequested`
- `CategoryCreateRequested(name, color, imagePath?)`
- `CategoryUpdateRequested(category)`
- `CategoryDeleteRequested(categoryId, deleteProducts)`

**States:**
- `CategoryInitial`
- `CategoryLoading`
- `CategorySuccess(categories: List<Category>)`
- `CategoryError(message)`

### ProductBloc

**Events:**
- `ProductsLoadRequested(categoryId?)`
- `ProductsRefreshRequested` — triggered when categories change
- `ProductCreateRequested(product)`
- `ProductUpdateRequested(product)`
- `ProductDeleteRequested(productId)`

**States:**
- `ProductInitial`
- `ProductLoading`
- `ProductSuccess(products: List<Product>)`
- `ProductError(message)`

### Coordination

When `CategoryBloc` emits `CategorySuccess` after a delete, `CatalogPage` listens and dispatches `ProductsRefreshRequested` to `ProductBloc`. This keeps the BLoCs decoupled — they don't know about each other.

## Validation Rules

| Field | Rule |
|---|---|
| `Category.name` | Required, non-empty |
| `Category.color` | Required (default provided by UI color picker) |
| `Product.name` | Required, non-empty |
| `Product.ticketName` | Optional in form. If empty, use case sets it to `product.name` |
| `Product.pvp` | Required, must be > 0 |
| `Product.ivaType` | Required, defaults to `general` |
| `Product.barcode` | Optional. If provided, must be unique across all products |

## Database

### New Drift Tables (in `catalog_tables.dart`)

**Categories table:**
- `id` (text, primary key)
- `name` (text)
- `color` (integer)
- `image_path` (text, nullable)

**Products table:**
- `id` (text, primary key)
- `name` (text)
- `ticket_name` (text)
- `pvp` (real)
- `iva_type` (text — stored as enum `.name`)
- `category_id` (text, nullable, FK → Categories)
- `image_path` (text, nullable)
- `barcode` (text, nullable, unique)

### Modified Tables

**Invoices:** Remove `customer_name` column.

**InvoiceLineItems:** Add `product_id` (text, nullable) and `iva_type` (text) columns.

### Migration Strategy

Destructive migration (development phase). Bump schema version to 2 with `destructiveFallback`.

## ImageService

Located at `core/core_data/services/image_service.dart`. Responsibilities:

- Resolve relative path → absolute local path using `path_provider`
- Save an image file to the correct relative path (e.g., `catalog/categories/{uuid}.jpg`)
- Delete an image file when entity is deleted
- Convention: `catalog/categories/{id}.ext` and `catalog/products/{id}.ext`
- On image update: delete the old file before saving the new one (same path, so effectively an overwrite)
- On entity deletion: delete the associated image file if it exists

## Routing

New route: `/catalog` registered via `CatalogRoutes` in `app_router.dart`. Both `CategoryBloc` and `ProductBloc` provided at route level via `MultiBlocProvider`.

## DI Registration

`registerCatalogFeature(GetIt sl)` registers in order:
1. DAOs (`CategoryDao`, `ProductDao`) — lazySingleton
2. Repository implementations (`CategoryRepositoryImpl`, `ProductRepositoryImpl`) — lazySingleton, registered against core interfaces
3. Use cases (all 9) — lazySingleton
4. BLoCs (`CategoryBloc`, `ProductBloc`) — factory

## Out of Scope

- Settings page with default IVA type (separate future feature)
- Product identifiers beyond barcode (QR, RFID, NFC)
- Nested/hierarchical categories
- Product tags
- Customer management on invoices
- POS sales screen integration (will consume core entities/repos when built)
- Image sync across devices
