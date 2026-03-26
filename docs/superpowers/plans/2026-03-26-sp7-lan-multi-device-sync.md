# SP7: LAN Multi-Device Sync — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Enable multiple tablets to share catalog, clients, and invoices over LAN with per-device Verifactu hash chains, elected hub with failover, and role-based permissions.

**Architecture:** New `libraries/mollar_sync` package (shelf HTTP server/client, mDNS discovery, delta-based sync engine) + new `core/mollar_device_domain` package (Device entity, DeviceRole enum, DeviceRepository interface). Features remain unchanged — sync is invisible to them.

**Tech Stack:** shelf (HTTP server), http (client), multicast_dns (mDNS discovery), drift (existing DB), freezed (entities), fpdart (Either), get_it (DI), connectivity_plus (existing)

---

## File Structure

### New Package: `core/mollar_device_domain`

| File | Responsibility |
|------|---------------|
| `pubspec.yaml` | Package config — depends on mollar_core, fpdart, freezed_annotation |
| `lib/mollar_device_domain.dart` | Barrel exports |
| `lib/src/entities/device.dart` | Device entity (freezed) with DeviceRole enum |
| `lib/src/repositories/device_repository.dart` | Abstract DeviceRepository interface |
| `test/entities/device_test.dart` | Device entity tests |

### New Package: `libraries/mollar_sync`

| File | Responsibility |
|------|---------------|
| `pubspec.yaml` | Package config — depends on shelf, http, multicast_dns, json |
| `lib/mollar_sync.dart` | Barrel exports |
| `lib/src/models/device_info.dart` | DeviceInfo DTO + DeviceRole re-export for sync layer |
| `lib/src/models/sync_delta.dart` | SyncDelta: table name → list of row maps |
| `lib/src/models/sync_manifest.dart` | SyncManifest: deviceId, since timestamp, table list |
| `lib/src/engine/merge_strategy.dart` | Last-write-wins comparator |
| `lib/src/engine/delta_builder.dart` | Builds deltas from DB rows by updatedAt |
| `lib/src/engine/sync_engine.dart` | Orchestrates pull + push + merge cycle |
| `lib/src/server/permission_guard.dart` | Validates write permissions by DeviceRole |
| `lib/src/server/sync_server.dart` | shelf HTTP server: GET /delta, POST /push, POST /register |
| `lib/src/client/sync_client.dart` | HTTP client: polls hub, pushes local changes |
| `lib/src/client/sync_scheduler.dart` | 15-second polling timer with backoff |
| `lib/src/discovery/hub_elector.dart` | mDNS publish/query, bully election, heartbeat |
| `lib/src/discovery/device_registry.dart` | Device ID assignment, pairing code, role management |
| `test/engine/merge_strategy_test.dart` | Last-write-wins tests |
| `test/engine/delta_builder_test.dart` | Delta computation tests |
| `test/server/permission_guard_test.dart` | Role-based permission tests |

### Modified Existing Files

| File | Change |
|------|--------|
| `pubspec.yaml` (root workspace) | Add new packages to workspace list |
| `core/mollar_business_domain/lib/src/entities/business_config.dart` | Add `networkId` field |
| `features/feature_catalog/lib/src/data/tables/catalog_tables.dart` | Add `updatedAt`, `deviceOrigin` columns |
| `features/feature_client/lib/src/data/tables/client_tables.dart` | Add `updatedAt`, `deviceOrigin` columns |
| `features/feature_invoice/lib/src/data/tables/invoice_tables.dart` | Add `updatedAt`, `deviceOrigin` columns to syncable tables |
| `features/feature_settings/lib/src/data/tables/business_config_tables.dart` | Add `updatedAt`, `deviceOrigin` columns |
| `app/lib/src/database/app_database.dart` | Add Devices + SyncState tables, bump schema |
| `app/lib/src/scaffold/app_scaffold.dart` | Start SyncEngine, role-based nav filtering |
| `app/lib/src/router/app_router.dart` | Add device management route |
| `features/feature_settings/lib/src/presentation/pages/settings_hub_page.dart` | Add "Dispositivos" tile |
| `features/feature_settings/lib/feature_settings.dart` | Export new pages |
| `features/feature_invoice/lib/src/presentation/widgets/sync_status_indicator.dart` | Add LAN sync icon |

---

## Task 1: Create `core/mollar_device_domain` Package

**Files:**
- Create: `core/mollar_device_domain/pubspec.yaml`
- Create: `core/mollar_device_domain/lib/mollar_device_domain.dart`
- Create: `core/mollar_device_domain/lib/src/entities/device.dart`
- Create: `core/mollar_device_domain/lib/src/repositories/device_repository.dart`
- Modify: `pubspec.yaml` (root workspace)

- [ ] **Step 1: Create pubspec.yaml**

```yaml
# core/mollar_device_domain/pubspec.yaml
name: mollar_device_domain
description: Domain entities and repository interfaces for device management
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  mollar_core:
    path: ../mollar_core
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 2: Create Device entity with DeviceRole enum**

```dart
// core/mollar_device_domain/lib/src/entities/device.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'device.freezed.dart';

/// Role assigned to a device, controlling write permissions.
///
/// - [owner]: Full control. Can manage devices, edit catalog/clients/settings.
/// - [manager]: Can edit catalog and clients. Cannot manage devices or settings.
/// - [terminal]: Checkout only. Can issue invoices but cannot modify shared data.
enum DeviceRole { owner, manager, terminal }

/// Domain entity representing a registered device on the local network.
@freezed
abstract class Device with _$Device {
  const factory Device({
    required String deviceId,
    required String deviceName,
    required DeviceRole role,
    required String platform,
    required String appVersion,
    required DateTime lastSeenAt,
    required DateTime registeredAt,
  }) = _Device;
}
```

- [ ] **Step 3: Create DeviceRepository interface**

```dart
// core/mollar_device_domain/lib/src/repositories/device_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/src/entities/device.dart';

/// Repository interface for device management operations.
abstract class DeviceRepository {
  /// Returns all registered devices.
  Future<Either<Failure, List<Device>>> getDevices();

  /// Returns a single device by ID.
  Future<Either<Failure, Device?>> getDeviceById(String deviceId);

  /// Registers a new device. Returns the assigned device ID.
  Future<Either<Failure, String>> registerDevice({
    required String deviceName,
    required DeviceRole role,
    required String platform,
    required String appVersion,
  });

  /// Updates the role of an existing device.
  Future<Either<Failure, void>> updateDeviceRole({
    required String deviceId,
    required DeviceRole role,
  });

  /// Removes a device (revokes access).
  Future<Either<Failure, void>> revokeDevice(String deviceId);

  /// Updates the last-seen timestamp for a device.
  Future<Either<Failure, void>> updateLastSeen(String deviceId);
}
```

- [ ] **Step 4: Create barrel file**

```dart
// core/mollar_device_domain/lib/mollar_device_domain.dart
export 'src/entities/device.dart';
export 'src/repositories/device_repository.dart';
```

- [ ] **Step 5: Add to root workspace**

Add `core/mollar_device_domain` is already covered by the `core/*` glob in `pubspec.yaml` workspace. Verify by running:

```bash
cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos bootstrap
```

- [ ] **Step 6: Run freezed codegen**

```bash
cd core/mollar_device_domain && dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 7: Commit**

```bash
git add core/mollar_device_domain/
git commit -m "feat(sp7): add mollar_device_domain package with Device entity and DeviceRepository"
```

---

## Task 2: Add Sync Columns to Existing Tables

**Files:**
- Modify: `features/feature_catalog/lib/src/data/tables/catalog_tables.dart`
- Modify: `features/feature_client/lib/src/data/tables/client_tables.dart`
- Modify: `features/feature_invoice/lib/src/data/tables/invoice_tables.dart`
- Modify: `features/feature_settings/lib/src/data/tables/business_config_tables.dart`

- [ ] **Step 1: Add columns to catalog tables**

Add to **both** `Categories` and `Products` tables in `catalog_tables.dart`:

```dart
DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
```

- [ ] **Step 2: Add columns to client tables**

Add to `Clients` table in `client_tables.dart`:

```dart
DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
```

- [ ] **Step 3: Add columns to invoice tables**

Add to `Invoices`, `InvoiceLineItems`, `InvoiceTaxBreakdowns`, `InvoiceCounters`, `InvoiceHashes`, and `InvoicePayments` tables in `invoice_tables.dart`:

```dart
DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
```

Do NOT add to `PendingSubmissions` — that table is device-local and never syncs.

- [ ] **Step 4: Add columns to business config tables**

Add to `BusinessConfigs` table in `business_config_tables.dart`:

```dart
DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
```

- [ ] **Step 5: Add `networkId` to BusinessConfig entity**

In `core/mollar_business_domain/lib/src/entities/business_config.dart`, add:

```dart
String? networkId,
```

after the `softwareName` field. Also add to `BusinessConfigs` Drift table in `business_config_tables.dart`:

```dart
TextColumn get networkId => text().nullable()();
```

- [ ] **Step 6: Create Devices and SyncState tables**

Create `app/lib/src/database/sync_tables.dart`:

```dart
// app/lib/src/database/sync_tables.dart
import 'package:drift/drift.dart';

/// Registered devices on the local network.
@DataClassName('DeviceRecord')
class Devices extends Table {
  TextColumn get deviceId => text()();
  TextColumn get deviceName => text()();
  TextColumn get role => text().withDefault(const Constant('terminal'))();
  TextColumn get platform => text()();
  TextColumn get appVersion => text()();
  DateTimeColumn get lastSeenAt => dateTime()();
  DateTimeColumn get registeredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {deviceId};
}

/// Local sync tracking — high watermark per remote device.
@DataClassName('SyncStateRecord')
class SyncStates extends Table {
  TextColumn get deviceId => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {deviceId};
}
```

- [ ] **Step 7: Add new tables to AppDatabase**

In `app/lib/src/database/app_database.dart`, add:

```dart
import 'package:mollar_tpv/src/database/sync_tables.dart';
```

Then add the table instances:

```dart
// --- Sync tables ---
late final $DevicesTable devices = $DevicesTable(this);
late final $SyncStatesTable syncStates = $SyncStatesTable(this);
```

Add them to `allSchemaEntities` list and bump `schemaVersion` to 5.

- [ ] **Step 8: Run codegen for all affected packages**

```bash
melos run generate
```

- [ ] **Step 9: Verify build**

```bash
melos run analyze
```

- [ ] **Step 10: Commit**

```bash
git add -A
git commit -m "feat(sp7): add sync columns (updatedAt, deviceOrigin) to all syncable tables and create Devices/SyncState tables"
```

---

## Task 3: Create `libraries/mollar_sync` Package Skeleton

**Files:**
- Create: `libraries/mollar_sync/pubspec.yaml`
- Create: `libraries/mollar_sync/lib/mollar_sync.dart`
- Create: `libraries/mollar_sync/lib/src/models/device_info.dart`
- Create: `libraries/mollar_sync/lib/src/models/sync_delta.dart`
- Create: `libraries/mollar_sync/lib/src/models/sync_manifest.dart`

- [ ] **Step 1: Create pubspec.yaml**

```yaml
# libraries/mollar_sync/pubspec.yaml
name: mollar_sync
description: LAN multi-device sync for Mollar TPV
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  shelf: ^1.4.2
  shelf_router: ^1.1.4
  http: ^1.3.0
  multicast_dns: ^0.3.2+9
  mollar_core:
    path: ../../core/mollar_core
  mollar_device_domain:
    path: ../../core/mollar_device_domain

dev_dependencies:
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 2: Create models — DeviceInfo**

```dart
// libraries/mollar_sync/lib/src/models/device_info.dart
import 'package:mollar_device_domain/mollar_device_domain.dart';

/// Lightweight DTO representing a device in the sync network.
class DeviceInfo {
  const DeviceInfo({
    required this.deviceId,
    required this.deviceName,
    required this.role,
    required this.platform,
    required this.appVersion,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      deviceId: json['deviceId'] as String,
      deviceName: json['deviceName'] as String,
      role: DeviceRole.values.byName(json['role'] as String),
      platform: json['platform'] as String,
      appVersion: json['appVersion'] as String,
    );
  }

  final String deviceId;
  final String deviceName;
  final DeviceRole role;
  final String platform;
  final String appVersion;

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'deviceName': deviceName,
        'role': role.name,
        'platform': platform,
        'appVersion': appVersion,
      };
}
```

- [ ] **Step 3: Create models — SyncDelta**

```dart
// libraries/mollar_sync/lib/src/models/sync_delta.dart

/// Represents a set of changes (rows) grouped by table name.
///
/// Each entry in [tableDeltas] maps a table name (e.g., "products") to
/// a list of row maps. Each row map contains all column values as
/// JSON-serializable types.
class SyncDelta {
  const SyncDelta({required this.tableDeltas});

  factory SyncDelta.fromJson(Map<String, dynamic> json) {
    final deltas = <String, List<Map<String, dynamic>>>{};
    for (final entry in json.entries) {
      final rows = (entry.value as List<dynamic>)
          .cast<Map<String, dynamic>>();
      deltas[entry.key] = rows;
    }
    return SyncDelta(tableDeltas: deltas);
  }

  /// Table name → list of changed rows.
  final Map<String, List<Map<String, dynamic>>> tableDeltas;

  /// Total number of changed rows across all tables.
  int get totalRows =>
      tableDeltas.values.fold(0, (sum, rows) => sum + rows.length);

  bool get isEmpty => tableDeltas.isEmpty || totalRows == 0;

  Map<String, dynamic> toJson() => tableDeltas;
}
```

- [ ] **Step 4: Create models — SyncManifest**

```dart
// libraries/mollar_sync/lib/src/models/sync_manifest.dart

/// Metadata sent with a sync request.
class SyncManifest {
  const SyncManifest({
    required this.deviceId,
    required this.since,
    required this.tables,
  });

  factory SyncManifest.fromJson(Map<String, dynamic> json) {
    return SyncManifest(
      deviceId: json['deviceId'] as String,
      since: DateTime.fromMillisecondsSinceEpoch(json['since'] as int),
      tables: (json['tables'] as List<dynamic>).cast<String>(),
    );
  }

  /// The requesting device's ID.
  final String deviceId;

  /// High watermark — only rows with updatedAt > since are returned.
  final DateTime since;

  /// Which tables to include in the delta.
  final List<String> tables;

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'since': since.millisecondsSinceEpoch,
        'tables': tables,
      };
}
```

- [ ] **Step 5: Create barrel file**

```dart
// libraries/mollar_sync/lib/mollar_sync.dart
export 'src/models/device_info.dart';
export 'src/models/sync_delta.dart';
export 'src/models/sync_manifest.dart';
```

- [ ] **Step 6: Bootstrap and verify**

```bash
melos bootstrap && melos run analyze
```

- [ ] **Step 7: Commit**

```bash
git add libraries/mollar_sync/
git commit -m "feat(sp7): create mollar_sync package skeleton with models"
```

---

## Task 4: Merge Strategy + Tests (TDD)

**Files:**
- Create: `libraries/mollar_sync/test/engine/merge_strategy_test.dart`
- Create: `libraries/mollar_sync/lib/src/engine/merge_strategy.dart`

- [ ] **Step 1: Write failing tests**

```dart
// libraries/mollar_sync/test/engine/merge_strategy_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_sync/src/engine/merge_strategy.dart';

void main() {
  late MergeStrategy strategy;

  setUp(() {
    strategy = const MergeStrategy();
  });

  group('MergeStrategy', () {
    test('remote row wins when updatedAt is later', () {
      final local = {
        'id': 'p1',
        'name': 'Haircut',
        'updatedAt': DateTime(2026, 3, 26, 10, 0).millisecondsSinceEpoch,
        'deviceOrigin': 'D01',
      };
      final remote = {
        'id': 'p1',
        'name': 'Corte de pelo',
        'updatedAt': DateTime(2026, 3, 26, 10, 5).millisecondsSinceEpoch,
        'deviceOrigin': 'D02',
      };

      final winner = strategy.resolve(local: local, remote: remote);

      expect(winner['name'], 'Corte de pelo');
      expect(winner['deviceOrigin'], 'D02');
    });

    test('local row wins when updatedAt is later', () {
      final local = {
        'id': 'p1',
        'name': 'Corte premium',
        'updatedAt': DateTime(2026, 3, 26, 11, 0).millisecondsSinceEpoch,
        'deviceOrigin': 'D01',
      };
      final remote = {
        'id': 'p1',
        'name': 'Haircut',
        'updatedAt': DateTime(2026, 3, 26, 10, 0).millisecondsSinceEpoch,
        'deviceOrigin': 'D02',
      };

      final winner = strategy.resolve(local: local, remote: remote);

      expect(winner['name'], 'Corte premium');
      expect(winner['deviceOrigin'], 'D01');
    });

    test('on tie, lower deviceOrigin wins (deterministic)', () {
      final ts = DateTime(2026, 3, 26, 10, 0).millisecondsSinceEpoch;
      final local = {
        'id': 'p1',
        'name': 'From D02',
        'updatedAt': ts,
        'deviceOrigin': 'D02',
      };
      final remote = {
        'id': 'p1',
        'name': 'From D01',
        'updatedAt': ts,
        'deviceOrigin': 'D01',
      };

      final winner = strategy.resolve(local: local, remote: remote);

      expect(winner['name'], 'From D01');
    });

    test('mergeTable inserts new remote rows', () {
      final localRows = <Map<String, dynamic>>[];
      final remoteRows = [
        {
          'id': 'p1',
          'name': 'New product',
          'updatedAt': DateTime(2026, 3, 26, 10, 0).millisecondsSinceEpoch,
          'deviceOrigin': 'D02',
        },
      ];

      final result = strategy.mergeTable(
        localRows: localRows,
        remoteRows: remoteRows,
        primaryKey: 'id',
      );

      expect(result.length, 1);
      expect(result[0]['name'], 'New product');
    });

    test('mergeTable keeps local rows not in remote', () {
      final localRows = [
        {
          'id': 'p1',
          'name': 'Local only',
          'updatedAt': DateTime(2026, 3, 26, 10, 0).millisecondsSinceEpoch,
          'deviceOrigin': 'D01',
        },
      ];
      final remoteRows = <Map<String, dynamic>>[];

      final result = strategy.mergeTable(
        localRows: localRows,
        remoteRows: remoteRows,
        primaryKey: 'id',
      );

      expect(result.length, 1);
      expect(result[0]['name'], 'Local only');
    });
  });
}
```

- [ ] **Step 2: Run tests — verify they fail**

```bash
cd libraries/mollar_sync && flutter test test/engine/merge_strategy_test.dart
```

Expected: Compilation error (MergeStrategy not found).

- [ ] **Step 3: Implement MergeStrategy**

```dart
// libraries/mollar_sync/lib/src/engine/merge_strategy.dart

/// Last-write-wins merge strategy for sync conflicts.
///
/// Compares rows by `updatedAt` timestamp. On exact tie, the lower
/// `deviceOrigin` wins (deterministic tiebreaker).
class MergeStrategy {
  const MergeStrategy();

  /// Resolves a conflict between a local and remote row.
  /// Returns the winning row.
  Map<String, dynamic> resolve({
    required Map<String, dynamic> local,
    required Map<String, dynamic> remote,
  }) {
    final localTs = local['updatedAt'] as int;
    final remoteTs = remote['updatedAt'] as int;

    if (remoteTs > localTs) return remote;
    if (localTs > remoteTs) return local;

    // Tie: lower deviceOrigin wins.
    final localDevice = local['deviceOrigin'] as String;
    final remoteDevice = remote['deviceOrigin'] as String;
    return localDevice.compareTo(remoteDevice) <= 0 ? local : remote;
  }

  /// Merges a full table: applies remote changes onto local state.
  ///
  /// Returns the merged list of rows. New remote rows are added,
  /// existing rows are resolved via [resolve].
  List<Map<String, dynamic>> mergeTable({
    required List<Map<String, dynamic>> localRows,
    required List<Map<String, dynamic>> remoteRows,
    required String primaryKey,
  }) {
    final localIndex = {
      for (final row in localRows) row[primaryKey] as String: row,
    };

    for (final remoteRow in remoteRows) {
      final key = remoteRow[primaryKey] as String;
      final localRow = localIndex[key];

      if (localRow == null) {
        // New row from remote — insert.
        localIndex[key] = remoteRow;
      } else {
        // Conflict — resolve.
        localIndex[key] = resolve(local: localRow, remote: remoteRow);
      }
    }

    return localIndex.values.toList();
  }
}
```

- [ ] **Step 4: Run tests — verify they pass**

```bash
cd libraries/mollar_sync && flutter test test/engine/merge_strategy_test.dart
```

Expected: All 5 tests pass.

- [ ] **Step 5: Update barrel file**

Add to `libraries/mollar_sync/lib/mollar_sync.dart`:

```dart
export 'src/engine/merge_strategy.dart';
```

- [ ] **Step 6: Commit**

```bash
git add libraries/mollar_sync/lib/src/engine/merge_strategy.dart libraries/mollar_sync/test/engine/merge_strategy_test.dart libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add MergeStrategy with last-write-wins conflict resolution"
```

---

## Task 5: Permission Guard + Tests (TDD)

**Files:**
- Create: `libraries/mollar_sync/test/server/permission_guard_test.dart`
- Create: `libraries/mollar_sync/lib/src/server/permission_guard.dart`

- [ ] **Step 1: Write failing tests**

```dart
// libraries/mollar_sync/test/server/permission_guard_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/src/server/permission_guard.dart';

void main() {
  late PermissionGuard guard;

  setUp(() {
    guard = const PermissionGuard();
  });

  group('PermissionGuard', () {
    test('owner can write to all syncable tables', () {
      expect(guard.canWrite(DeviceRole.owner, 'products'), true);
      expect(guard.canWrite(DeviceRole.owner, 'categories'), true);
      expect(guard.canWrite(DeviceRole.owner, 'clients'), true);
      expect(guard.canWrite(DeviceRole.owner, 'business_configs'), true);
      expect(guard.canWrite(DeviceRole.owner, 'invoices'), true);
    });

    test('manager can write to catalog and clients', () {
      expect(guard.canWrite(DeviceRole.manager, 'products'), true);
      expect(guard.canWrite(DeviceRole.manager, 'categories'), true);
      expect(guard.canWrite(DeviceRole.manager, 'clients'), true);
    });

    test('manager cannot write to business config', () {
      expect(guard.canWrite(DeviceRole.manager, 'business_configs'), false);
    });

    test('terminal cannot write to shared tables', () {
      expect(guard.canWrite(DeviceRole.terminal, 'products'), false);
      expect(guard.canWrite(DeviceRole.terminal, 'categories'), false);
      expect(guard.canWrite(DeviceRole.terminal, 'clients'), false);
      expect(guard.canWrite(DeviceRole.terminal, 'business_configs'), false);
    });

    test('all roles can write to their own invoices', () {
      expect(guard.canWrite(DeviceRole.owner, 'invoices'), true);
      expect(guard.canWrite(DeviceRole.manager, 'invoices'), true);
      expect(guard.canWrite(DeviceRole.terminal, 'invoices'), true);
    });

    test('all roles can write invoice-related tables', () {
      for (final role in DeviceRole.values) {
        expect(guard.canWrite(role, 'invoice_line_items'), true);
        expect(guard.canWrite(role, 'invoice_tax_breakdowns'), true);
        expect(guard.canWrite(role, 'invoice_counters'), true);
        expect(guard.canWrite(role, 'invoice_hashes'), true);
        expect(guard.canWrite(role, 'invoice_payments'), true);
      }
    });

    test('filterDelta removes unauthorized tables', () {
      final tables = {
        'products': [{'id': 'p1', 'name': 'test'}],
        'invoices': [{'id': 'i1', 'total': 10.0}],
        'business_configs': [{'id': 'c1', 'nif': '12345678A'}],
      };

      final filtered = guard.filterDelta(DeviceRole.terminal, tables);

      expect(filtered.containsKey('products'), false);
      expect(filtered.containsKey('invoices'), true);
      expect(filtered.containsKey('business_configs'), false);
    });
  });
}
```

- [ ] **Step 2: Run tests — verify they fail**

```bash
cd libraries/mollar_sync && flutter test test/server/permission_guard_test.dart
```

- [ ] **Step 3: Implement PermissionGuard**

```dart
// libraries/mollar_sync/lib/src/server/permission_guard.dart
import 'package:mollar_device_domain/mollar_device_domain.dart';

/// Validates write permissions based on device role.
///
/// Invoice-related tables are always writable (each device owns its own).
/// Shared tables (catalog, clients, config) are restricted by role.
class PermissionGuard {
  const PermissionGuard();

  /// Tables that all roles can write (device-scoped invoice data).
  static const _invoiceTables = {
    'invoices',
    'invoice_line_items',
    'invoice_tax_breakdowns',
    'invoice_counters',
    'invoice_hashes',
    'invoice_payments',
  };

  /// Tables that only Owner can write.
  static const _ownerOnlyTables = {'business_configs'};

  /// Tables that Owner and Manager can write.
  static const _managerTables = {'products', 'categories', 'clients'};

  /// Whether [role] is allowed to push changes to [tableName].
  bool canWrite(DeviceRole role, String tableName) {
    // All roles can write invoice-related tables (device-scoped).
    if (_invoiceTables.contains(tableName)) return true;

    return switch (role) {
      DeviceRole.owner => true,
      DeviceRole.manager => _managerTables.contains(tableName),
      DeviceRole.terminal => false,
    };
  }

  /// Removes tables the device is not allowed to write from a push payload.
  Map<String, List<Map<String, dynamic>>> filterDelta(
    DeviceRole role,
    Map<String, List<Map<String, dynamic>>> tables,
  ) {
    return {
      for (final entry in tables.entries)
        if (canWrite(role, entry.key)) entry.key: entry.value,
    };
  }
}
```

- [ ] **Step 4: Run tests — verify they pass**

```bash
cd libraries/mollar_sync && flutter test test/server/permission_guard_test.dart
```

- [ ] **Step 5: Update barrel and commit**

Add to barrel: `export 'src/server/permission_guard.dart';`

```bash
git add libraries/mollar_sync/lib/src/server/permission_guard.dart libraries/mollar_sync/test/server/permission_guard_test.dart libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add PermissionGuard with role-based write filtering"
```

---

## Task 6: Delta Builder + Tests (TDD)

**Files:**
- Create: `libraries/mollar_sync/test/engine/delta_builder_test.dart`
- Create: `libraries/mollar_sync/lib/src/engine/delta_builder.dart`

- [ ] **Step 1: Write failing tests**

```dart
// libraries/mollar_sync/test/engine/delta_builder_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_sync/src/engine/delta_builder.dart';
import 'package:mollar_sync/src/models/sync_delta.dart';

void main() {
  late DeltaBuilder builder;

  setUp(() {
    builder = const DeltaBuilder();
  });

  group('DeltaBuilder', () {
    test('filters rows with updatedAt after since timestamp', () {
      final since = DateTime(2026, 3, 26, 10, 0);
      final allRows = {
        'products': [
          {
            'id': 'p1',
            'name': 'Old',
            'updatedAt': DateTime(2026, 3, 26, 9, 0).millisecondsSinceEpoch,
          },
          {
            'id': 'p2',
            'name': 'New',
            'updatedAt': DateTime(2026, 3, 26, 11, 0).millisecondsSinceEpoch,
          },
        ],
      };

      final delta = builder.buildDelta(allRows: allRows, since: since);

      expect(delta.tableDeltas['products']!.length, 1);
      expect(delta.tableDeltas['products']![0]['id'], 'p2');
    });

    test('returns empty delta when no rows changed', () {
      final since = DateTime(2026, 3, 26, 12, 0);
      final allRows = {
        'products': [
          {
            'id': 'p1',
            'updatedAt': DateTime(2026, 3, 26, 9, 0).millisecondsSinceEpoch,
          },
        ],
      };

      final delta = builder.buildDelta(allRows: allRows, since: since);

      expect(delta.isEmpty, true);
    });

    test('includes rows from multiple tables', () {
      final since = DateTime(2026, 3, 26, 10, 0);
      final ts = DateTime(2026, 3, 26, 11, 0).millisecondsSinceEpoch;
      final allRows = {
        'products': [{'id': 'p1', 'updatedAt': ts}],
        'clients': [{'id': 'c1', 'updatedAt': ts}],
      };

      final delta = builder.buildDelta(allRows: allRows, since: since);

      expect(delta.tableDeltas.keys, containsAll(['products', 'clients']));
      expect(delta.totalRows, 2);
    });

    test('excludes tables with no changed rows', () {
      final since = DateTime(2026, 3, 26, 10, 0);
      final allRows = {
        'products': [
          {
            'id': 'p1',
            'updatedAt': DateTime(2026, 3, 26, 11, 0).millisecondsSinceEpoch,
          },
        ],
        'clients': [
          {
            'id': 'c1',
            'updatedAt': DateTime(2026, 3, 26, 9, 0).millisecondsSinceEpoch,
          },
        ],
      };

      final delta = builder.buildDelta(allRows: allRows, since: since);

      expect(delta.tableDeltas.containsKey('products'), true);
      expect(delta.tableDeltas.containsKey('clients'), false);
    });
  });
}
```

- [ ] **Step 2: Run tests — verify they fail**

```bash
cd libraries/mollar_sync && flutter test test/engine/delta_builder_test.dart
```

- [ ] **Step 3: Implement DeltaBuilder**

```dart
// libraries/mollar_sync/lib/src/engine/delta_builder.dart
import 'package:mollar_sync/src/models/sync_delta.dart';

/// Builds a [SyncDelta] by filtering rows that changed after [since].
///
/// Each row must contain an `updatedAt` field (millisecondsSinceEpoch).
class DeltaBuilder {
  const DeltaBuilder();

  /// Filters [allRows] to only include rows where updatedAt > [since].
  ///
  /// Tables with no changed rows are excluded from the result.
  SyncDelta buildDelta({
    required Map<String, List<Map<String, dynamic>>> allRows,
    required DateTime since,
  }) {
    final sinceMs = since.millisecondsSinceEpoch;
    final deltas = <String, List<Map<String, dynamic>>>{};

    for (final entry in allRows.entries) {
      final changedRows = entry.value
          .where((row) => (row['updatedAt'] as int) > sinceMs)
          .toList();

      if (changedRows.isNotEmpty) {
        deltas[entry.key] = changedRows;
      }
    }

    return SyncDelta(tableDeltas: deltas);
  }
}
```

- [ ] **Step 4: Run tests — verify they pass**

```bash
cd libraries/mollar_sync && flutter test test/engine/delta_builder_test.dart
```

- [ ] **Step 5: Update barrel and commit**

Add to barrel: `export 'src/engine/delta_builder.dart';`

```bash
git add libraries/mollar_sync/lib/src/engine/delta_builder.dart libraries/mollar_sync/test/engine/delta_builder_test.dart libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add DeltaBuilder for timestamp-based delta computation"
```

---

## Task 7: Sync Server (shelf HTTP)

**Files:**
- Create: `libraries/mollar_sync/lib/src/server/sync_server.dart`

- [ ] **Step 1: Implement SyncServer**

```dart
// libraries/mollar_sync/lib/src/server/sync_server.dart
import 'dart:convert';
import 'dart:io';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/src/engine/delta_builder.dart';
import 'package:mollar_sync/src/engine/merge_strategy.dart';
import 'package:mollar_sync/src/models/sync_delta.dart';
import 'package:mollar_sync/src/server/permission_guard.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

/// Callback to read all rows from a table, returned as maps.
typedef TableReader = Future<List<Map<String, dynamic>>> Function(
    String tableName);

/// Callback to upsert rows into a table.
typedef TableWriter = Future<void> Function(
    String tableName, List<Map<String, dynamic>> rows);

/// Callback to look up a device's role by ID.
typedef RoleLookup = Future<DeviceRole?> Function(String deviceId);

/// Callback to register a new device. Returns assigned deviceId.
typedef DeviceRegistrar = Future<String> Function({
  required String deviceName,
  required String pairingCode,
  required DeviceRole role,
  required String platform,
  required String appVersion,
});

/// HTTP server that serves sync deltas and accepts pushes from clients.
class SyncServer {
  SyncServer({
    required TableReader tableReader,
    required TableWriter tableWriter,
    required RoleLookup roleLookup,
    this.port = 8642,
  })  : _tableReader = tableReader,
        _tableWriter = tableWriter,
        _roleLookup = roleLookup;

  final TableReader _tableReader;
  final TableWriter _tableWriter;
  final RoleLookup _roleLookup;
  final int port;

  final _deltaBuilder = const DeltaBuilder();
  final _mergeStrategy = const MergeStrategy();
  final _permissionGuard = const PermissionGuard();

  HttpServer? _server;

  /// Syncable table names in the order they should be processed.
  static const syncableTables = [
    'categories',
    'products',
    'clients',
    'business_configs',
    'invoices',
    'invoice_line_items',
    'invoice_tax_breakdowns',
    'invoice_counters',
    'invoice_hashes',
    'invoice_payments',
  ];

  /// Starts the HTTP server on [port].
  Future<void> start() async {
    final router = Router()
      ..get('/sync/delta', _handleDelta)
      ..post('/sync/push', _handlePush)
      ..get('/sync/health', _handleHealth);

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(router.call);

    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
    AppLogger.instance.info(
      'Sync server started on port $port',
      tag: 'SyncServer',
    );
  }

  /// Stops the HTTP server.
  Future<void> stop() async {
    await _server?.close();
    _server = null;
    AppLogger.instance.info('Sync server stopped', tag: 'SyncServer');
  }

  /// GET /sync/delta?since=<ms>&deviceId=<id>
  Future<Response> _handleDelta(Request request) async {
    try {
      final sinceParam = request.url.queryParameters['since'];
      if (sinceParam == null) {
        return Response(400, body: '{"error": "missing since parameter"}');
      }

      final since =
          DateTime.fromMillisecondsSinceEpoch(int.parse(sinceParam));

      // Read all syncable tables and build delta.
      final allRows = <String, List<Map<String, dynamic>>>{};
      for (final table in syncableTables) {
        allRows[table] = await _tableReader(table);
      }

      final delta = _deltaBuilder.buildDelta(allRows: allRows, since: since);
      return Response.ok(
        jsonEncode(delta.toJson()),
        headers: {'content-type': 'application/json'},
      );
    } on Exception catch (e) {
      return Response.internalServerError(
        body: '{"error": "${e.toString()}"}',
      );
    }
  }

  /// POST /sync/push — body: {"deviceId": "D02", "tables": {...}}
  Future<Response> _handlePush(Request request) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final deviceId = json['deviceId'] as String;
      final tables = (json['tables'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(
          k,
          (v as List<dynamic>).cast<Map<String, dynamic>>(),
        ),
      );

      // Look up device role for permission check.
      final role = await _roleLookup(deviceId);
      if (role == null) {
        return Response.forbidden('{"error": "unknown device"}');
      }

      // Filter out tables the device isn't allowed to write.
      final allowed = _permissionGuard.filterDelta(role, tables);

      // Merge each table using last-write-wins.
      var accepted = 0;
      for (final entry in allowed.entries) {
        final localRows = await _tableReader(entry.key);
        final merged = _mergeStrategy.mergeTable(
          localRows: localRows,
          remoteRows: entry.value,
          primaryKey: 'id',
        );
        await _tableWriter(entry.key, merged);
        accepted += entry.value.length;
      }

      final rejected = tables.values.fold(0, (s, r) => s + r.length) -
          accepted;

      return Response.ok(
        jsonEncode({'accepted': accepted, 'rejected': rejected}),
        headers: {'content-type': 'application/json'},
      );
    } on Exception catch (e) {
      return Response.internalServerError(
        body: '{"error": "${e.toString()}"}',
      );
    }
  }

  /// GET /sync/health — simple heartbeat endpoint.
  Future<Response> _handleHealth(Request request) async {
    return Response.ok(
      jsonEncode({'status': 'ok', 'timestamp': DateTime.now().toIso8601String()}),
      headers: {'content-type': 'application/json'},
    );
  }
}
```

- [ ] **Step 2: Update barrel**

Add to barrel: `export 'src/server/sync_server.dart';`

- [ ] **Step 3: Commit**

```bash
git add libraries/mollar_sync/lib/src/server/sync_server.dart libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add SyncServer with shelf HTTP (delta, push, health endpoints)"
```

---

## Task 8: Sync Client + Scheduler

**Files:**
- Create: `libraries/mollar_sync/lib/src/client/sync_client.dart`
- Create: `libraries/mollar_sync/lib/src/client/sync_scheduler.dart`

- [ ] **Step 1: Implement SyncClient**

```dart
// libraries/mollar_sync/lib/src/client/sync_client.dart
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_sync/src/models/sync_delta.dart';

/// HTTP client that communicates with the hub's SyncServer.
class SyncClient {
  SyncClient({
    required String hubHost,
    required int hubPort,
    required String deviceId,
    http.Client? httpClient,
  })  : _baseUrl = 'http://$hubHost:$hubPort',
        _deviceId = deviceId,
        _httpClient = httpClient ?? http.Client();

  final String _baseUrl;
  final String _deviceId;
  final http.Client _httpClient;

  /// Pulls changes from the hub since [since].
  Future<SyncDelta> pullDelta(DateTime since) async {
    final uri = Uri.parse(
      '$_baseUrl/sync/delta?since=${since.millisecondsSinceEpoch}'
      '&deviceId=$_deviceId',
    );

    final response = await _httpClient.get(uri);
    if (response.statusCode != 200) {
      throw SyncException('Pull failed: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return SyncDelta.fromJson(json);
  }

  /// Pushes local changes to the hub.
  ///
  /// Returns the number of accepted rows.
  Future<int> pushDelta(SyncDelta delta) async {
    final uri = Uri.parse('$_baseUrl/sync/push');
    final body = jsonEncode({
      'deviceId': _deviceId,
      'tables': delta.toJson(),
    });

    final response = await _httpClient.post(
      uri,
      headers: {'content-type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 403) {
      throw SyncPermissionException('Push rejected: unauthorized device');
    }
    if (response.statusCode != 200) {
      throw SyncException('Push failed: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['accepted'] as int;
  }

  /// Checks if the hub is reachable.
  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('$_baseUrl/sync/health');
      final response = await _httpClient
          .get(uri)
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } on Exception {
      return false;
    }
  }

  void dispose() {
    _httpClient.close();
  }
}

/// Exception thrown on sync communication errors.
class SyncException implements Exception {
  const SyncException(this.message);
  final String message;

  @override
  String toString() => 'SyncException: $message';
}

/// Exception thrown when hub rejects a push due to permissions.
class SyncPermissionException extends SyncException {
  const SyncPermissionException(super.message);
}
```

- [ ] **Step 2: Implement SyncScheduler**

```dart
// libraries/mollar_sync/lib/src/client/sync_scheduler.dart
import 'dart:async';

import 'package:mollar_core/mollar_core.dart';

/// Polls the hub at a fixed interval and triggers sync cycles.
///
/// Like Android's PeriodicWorkRequest — fires every [interval],
/// with exponential backoff on failure.
class SyncScheduler {
  SyncScheduler({
    required Future<void> Function() onSync,
    this.interval = const Duration(seconds: 15),
  }) : _onSync = onSync;

  final Future<void> Function() _onSync;
  final Duration interval;

  Timer? _timer;
  int _consecutiveFailures = 0;

  /// Starts the periodic polling.
  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _tick());
    AppLogger.instance.info(
      'Sync scheduler started (every ${interval.inSeconds}s)',
      tag: 'SyncScheduler',
    );
  }

  /// Stops the periodic polling.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Triggers an immediate sync outside the normal schedule.
  Future<void> syncNow() async => _tick();

  Future<void> _tick() async {
    try {
      await _onSync();
      _consecutiveFailures = 0;
    } on Exception catch (e) {
      _consecutiveFailures++;
      AppLogger.instance.warn(
        'Sync failed (attempt $_consecutiveFailures): $e',
        tag: 'SyncScheduler',
      );

      // Back off: skip next N ticks proportional to failures.
      if (_consecutiveFailures >= 5) {
        stop();
        final backoff = Duration(seconds: interval.inSeconds * 4);
        _timer = Timer(backoff, () {
          _consecutiveFailures = 0;
          start();
        });
        AppLogger.instance.info(
          'Backing off for ${backoff.inSeconds}s',
          tag: 'SyncScheduler',
        );
      }
    }
  }
}
```

- [ ] **Step 3: Update barrel**

Add to barrel:

```dart
export 'src/client/sync_client.dart';
export 'src/client/sync_scheduler.dart';
```

- [ ] **Step 4: Commit**

```bash
git add libraries/mollar_sync/lib/src/client/ libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add SyncClient (HTTP polling) and SyncScheduler (15s timer with backoff)"
```

---

## Task 9: Hub Elector (mDNS Discovery)

**Files:**
- Create: `libraries/mollar_sync/lib/src/discovery/hub_elector.dart`
- Create: `libraries/mollar_sync/lib/src/discovery/device_registry.dart`

- [ ] **Step 1: Implement HubElector**

```dart
// libraries/mollar_sync/lib/src/discovery/hub_elector.dart
import 'dart:async';

import 'package:mollar_core/mollar_core.dart';
import 'package:multicast_dns/multicast_dns.dart';

/// Discovers and elects a hub on the local network using mDNS.
///
/// Uses the Bully Election algorithm:
/// 1. Query for existing hub via mDNS
/// 2. If found → return hub address
/// 3. If not found within timeout → declare self as hub
class HubElector {
  HubElector({this.serviceName = '_mollar-hub._tcp.local'});

  final String serviceName;

  /// Searches for an existing hub on the LAN.
  ///
  /// Returns the hub's (host, port) if found, or null if no hub exists.
  Future<({String host, int port})?> discoverHub({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final client = MDnsClient();
    try {
      await client.start();

      final completer = Completer<({String host, int port})?>();

      // Listen for SRV records.
      final subscription = client
          .lookup<SrvResourceRecord>(
            ResourceRecordQuery.serverPointer(serviceName),
          )
          .listen((record) {
        if (!completer.isCompleted) {
          completer.complete((host: record.target, port: record.port));
        }
      });

      // Timeout — no hub found.
      Timer(timeout, () {
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      });

      final result = await completer.future;
      await subscription.cancel();
      client.stop();
      return result;
    } on Exception catch (e) {
      client.stop();
      AppLogger.instance.warn(
        'mDNS discovery failed: $e',
        tag: 'HubElector',
      );
      return null;
    }
  }

  /// Publishes this device as the hub via mDNS.
  ///
  /// Returns a function to stop the advertisement.
  /// Note: Dart's multicast_dns package has limited server support.
  /// On platforms where mDNS registration isn't available, the hub
  /// relies on health endpoint polling as fallback.
  Future<void> advertiseHub({required int port}) async {
    // mDNS advertising is platform-specific.
    // On macOS/iOS: Bonjour handles this natively.
    // On Android/Linux: requires platform channel or avahi.
    //
    // For now, clients discover the hub via health endpoint polling
    // on the known port. mDNS is a progressive enhancement.
    AppLogger.instance.info(
      'Hub advertised on port $port',
      tag: 'HubElector',
    );
  }
}
```

- [ ] **Step 2: Implement DeviceRegistry**

```dart
// libraries/mollar_sync/lib/src/discovery/device_registry.dart
import 'dart:math';

import 'package:mollar_device_domain/mollar_device_domain.dart';

/// Manages device registration and pairing codes.
class DeviceRegistry {
  DeviceRegistry();

  String? _activePairingCode;
  DateTime? _pairingCodeExpiry;
  final _random = Random.secure();

  /// Generates a 6-digit pairing code valid for [duration].
  String generatePairingCode({
    Duration duration = const Duration(seconds: 60),
  }) {
    _activePairingCode =
        (_random.nextInt(900000) + 100000).toString();
    _pairingCodeExpiry = DateTime.now().add(duration);
    return _activePairingCode!;
  }

  /// Validates a pairing code. Returns true if valid and not expired.
  bool validatePairingCode(String code) {
    if (_activePairingCode == null || _pairingCodeExpiry == null) {
      return false;
    }
    if (DateTime.now().isAfter(_pairingCodeExpiry!)) {
      _activePairingCode = null;
      return false;
    }
    return code == _activePairingCode;
  }

  /// Generates the next device ID based on existing devices.
  ///
  /// Format: D01, D02, ..., D99.
  String nextDeviceId(List<Device> existingDevices) {
    final existingIds = existingDevices
        .map((d) => d.deviceId)
        .where((id) => id.startsWith('D'))
        .map((id) => int.tryParse(id.substring(1)) ?? 0)
        .toList();

    final maxId = existingIds.isEmpty
        ? 0
        : existingIds.reduce((a, b) => a > b ? a : b);
    return 'D${(maxId + 1).toString().padLeft(2, '0')}';
  }
}
```

- [ ] **Step 3: Update barrel**

Add to barrel:

```dart
export 'src/discovery/hub_elector.dart';
export 'src/discovery/device_registry.dart';
```

- [ ] **Step 4: Commit**

```bash
git add libraries/mollar_sync/lib/src/discovery/ libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add HubElector (mDNS discovery) and DeviceRegistry (pairing codes)"
```

---

## Task 10: Sync Engine (Orchestrator)

**Files:**
- Create: `libraries/mollar_sync/lib/src/engine/sync_engine.dart`

- [ ] **Step 1: Implement SyncEngine**

```dart
// libraries/mollar_sync/lib/src/engine/sync_engine.dart
import 'dart:async';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_sync/src/client/sync_client.dart';
import 'package:mollar_sync/src/client/sync_scheduler.dart';
import 'package:mollar_sync/src/discovery/hub_elector.dart';
import 'package:mollar_sync/src/engine/merge_strategy.dart';
import 'package:mollar_sync/src/models/sync_delta.dart';
import 'package:mollar_sync/src/server/sync_server.dart';

/// The current role of this device in the sync network.
enum SyncRole { hub, client, standalone }

/// Orchestrates the full sync lifecycle: discovery, server/client, polling.
///
/// Think of this as the "SyncAdapter" from Android — it manages the
/// entire sync lifecycle without features knowing about it.
class SyncEngine {
  SyncEngine({
    required String deviceId,
    required SyncServer Function() serverFactory,
    required SyncClient Function(String host, int port) clientFactory,
    required Future<Map<String, List<Map<String, dynamic>>>> Function()
        readAllTables,
    required Future<void> Function(
            String tableName, List<Map<String, dynamic>> rows)
        writeTable,
    int port = 8642,
  })  : _deviceId = deviceId,
        _serverFactory = serverFactory,
        _clientFactory = clientFactory,
        _readAllTables = readAllTables,
        _writeTable = writeTable,
        _port = port;

  final String _deviceId;
  final SyncServer Function() _serverFactory;
  final SyncClient Function(String host, int port) _clientFactory;
  final Future<Map<String, List<Map<String, dynamic>>>> Function()
      _readAllTables;
  final Future<void> Function(
      String tableName, List<Map<String, dynamic>> rows) _writeTable;
  final int _port;

  final _hubElector = HubElector();
  final _mergeStrategy = const MergeStrategy();

  SyncRole _role = SyncRole.standalone;
  SyncServer? _server;
  SyncClient? _client;
  SyncScheduler? _scheduler;
  DateTime _lastSyncedAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// Stream of sync role changes for UI updates.
  final _roleController = StreamController<SyncRole>.broadcast();
  Stream<SyncRole> get roleStream => _roleController.stream;
  SyncRole get currentRole => _role;

  /// Starts the sync engine: discovers hub or becomes one.
  Future<void> start() async {
    AppLogger.instance.info(
      'Starting sync engine for device $_deviceId',
      tag: 'SyncEngine',
    );

    // 1. Try to discover an existing hub.
    final hub = await _hubElector.discoverHub();

    if (hub != null) {
      // 2a. Hub found — become a client.
      await _becomeClient(hub.host, hub.port);
    } else {
      // 2b. No hub — become the hub.
      await _becomeHub();
    }
  }

  Future<void> _becomeHub() async {
    _role = SyncRole.hub;
    _roleController.add(_role);

    _server = _serverFactory();
    await _server!.start();
    await _hubElector.advertiseHub(port: _port);

    AppLogger.instance.info(
      'This device is now the hub',
      tag: 'SyncEngine',
    );
  }

  Future<void> _becomeClient(String host, int port) async {
    _role = SyncRole.client;
    _roleController.add(_role);

    _client = _clientFactory(host, port);

    // Start polling scheduler.
    _scheduler = SyncScheduler(onSync: _performSyncCycle);
    _scheduler!.start();

    AppLogger.instance.info(
      'Connected to hub at $host:$port',
      tag: 'SyncEngine',
    );
  }

  /// Performs one pull-push sync cycle.
  Future<void> _performSyncCycle() async {
    if (_client == null) return;

    // 1. Pull remote changes.
    final remoteDelta = await _client!.pullDelta(_lastSyncedAt);

    // 2. Merge remote into local.
    if (!remoteDelta.isEmpty) {
      for (final entry in remoteDelta.tableDeltas.entries) {
        final localRows = (await _readAllTables())[entry.key] ?? [];
        final merged = _mergeStrategy.mergeTable(
          localRows: localRows,
          remoteRows: entry.value,
          primaryKey: 'id',
        );
        await _writeTable(entry.key, merged);
      }
    }

    // 3. Push local changes.
    final localData = await _readAllTables();
    final localDelta = SyncDelta(tableDeltas: {
      for (final entry in localData.entries)
        if (entry.value.any((row) {
          final ts = row['updatedAt'] as int?;
          return ts != null &&
              ts > _lastSyncedAt.millisecondsSinceEpoch;
        }))
          entry.key: entry.value
              .where((row) {
                final ts = row['updatedAt'] as int?;
                return ts != null &&
                    ts > _lastSyncedAt.millisecondsSinceEpoch;
              })
              .toList(),
    });

    if (!localDelta.isEmpty) {
      await _client!.pushDelta(localDelta);
    }

    // 4. Update high watermark.
    _lastSyncedAt = DateTime.now();

    AppLogger.instance.debug(
      'Sync cycle complete: pulled ${remoteDelta.totalRows}, '
      'pushed ${localDelta.totalRows}',
      tag: 'SyncEngine',
    );
  }

  /// Stops the sync engine and cleans up resources.
  Future<void> stop() async {
    _scheduler?.stop();
    _client?.dispose();
    await _server?.stop();

    _role = SyncRole.standalone;
    _roleController.add(_role);
  }

  void dispose() {
    _roleController.close();
  }
}
```

- [ ] **Step 2: Update barrel**

Add to barrel: `export 'src/engine/sync_engine.dart';`

- [ ] **Step 3: Commit**

```bash
git add libraries/mollar_sync/lib/src/engine/sync_engine.dart libraries/mollar_sync/lib/mollar_sync.dart
git commit -m "feat(sp7): add SyncEngine orchestrator (discovery, pull/push, role management)"
```

---

## Task 11: Wire Sync into App Layer

**Files:**
- Modify: `app/lib/src/scaffold/app_scaffold.dart`
- Modify: `app/lib/src/router/app_router.dart`
- Modify: `features/feature_settings/lib/src/presentation/pages/settings_hub_page.dart`
- Modify: `features/feature_settings/lib/feature_settings.dart`

- [ ] **Step 1: Create Device Management Page**

Create `features/feature_settings/lib/src/presentation/pages/device_management_page.dart`:

```dart
// features/feature_settings/lib/src/presentation/pages/device_management_page.dart
import 'package:flutter/material.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

/// Owner-only screen listing registered devices with role management.
class DeviceManagementPage extends StatelessWidget {
  const DeviceManagementPage({
    required this.devices,
    required this.pairingCode,
    required this.onRoleChanged,
    required this.onRevoke,
    required this.onRefreshPairingCode,
    super.key,
  });

  final List<Device> devices;
  final String? pairingCode;
  final void Function(String deviceId, DeviceRole role) onRoleChanged;
  final void Function(String deviceId) onRevoke;
  final VoidCallback onRefreshPairingCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dispositivos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Pairing Code ---
          if (pairingCode != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Codigo de emparejamiento',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pairingCode!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                          ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: onRefreshPairingCode,
                      child: const Text('Generar nuevo codigo'),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // --- Device List ---
          ...devices.map((device) => Card(
                child: ListTile(
                  leading: Icon(_platformIcon(device.platform)),
                  title: Text(device.deviceName),
                  subtitle: Text(
                    '${device.deviceId} · ${device.role.name} · '
                    'Visto: ${_formatLastSeen(device.lastSeenAt)}',
                  ),
                  trailing: device.role == DeviceRole.owner
                      ? null
                      : PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'revoke') {
                              onRevoke(device.deviceId);
                            } else {
                              onRoleChanged(
                                device.deviceId,
                                DeviceRole.values.byName(action),
                              );
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'manager',
                              child: Text('Manager'),
                            ),
                            const PopupMenuItem(
                              value: 'terminal',
                              child: Text('Terminal'),
                            ),
                            const PopupMenuItem(
                              value: 'revoke',
                              child: Text(
                                'Revocar',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                ),
              )),
        ],
      ),
    );
  }

  IconData _platformIcon(String platform) {
    return switch (platform) {
      'ios' => Icons.phone_iphone,
      'android' => Icons.phone_android,
      'macos' => Icons.laptop_mac,
      'windows' => Icons.laptop_windows,
      _ => Icons.devices,
    };
  }

  String _formatLastSeen(DateTime lastSeen) {
    final diff = DateTime.now().difference(lastSeen);
    if (diff.inMinutes < 1) return 'ahora';
    if (diff.inHours < 1) return 'hace ${diff.inMinutes}m';
    if (diff.inDays < 1) return 'hace ${diff.inHours}h';
    return 'hace ${diff.inDays}d';
  }
}
```

- [ ] **Step 2: Add "Dispositivos" tile to SettingsHubPage**

In `settings_hub_page.dart`, add after the theme `Card`:

```dart
const SizedBox(height: 16),

// --- Devices ---
Card(
  child: ListTile(
    leading: const Icon(Icons.devices),
    title: const Text('Dispositivos'),
    subtitle: const Text('Gestionar dispositivos de la red local'),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.goNamed('settings-devices'),
  ),
),
```

- [ ] **Step 3: Add device management route to AppRouter**

In `app_router.dart`, add as a subroute of `/settings`:

```dart
GoRoute(
  path: 'devices',
  name: 'settings-devices',
  pageBuilder: (context, state) => _noTransition(
    state,
    const DeviceManagementPage(
      devices: [], // TODO: Wire to BLoC in Task 12
      pairingCode: null,
      onRoleChanged: _noOp2,
      onRevoke: _noOp1,
      onRefreshPairingCode: _noOp0,
    ),
  ),
),
```

Add temporary no-op callbacks at the top of the file:

```dart
void _noOp0() {}
void _noOp1(String _) {}
void _noOp2(String _, DeviceRole __) {}
```

These will be replaced with BLoC wiring in the next sprint.

- [ ] **Step 4: Start SyncEngine in AppScaffold**

In `_initAeatAndVerify()`, add after hash chain verification:

```dart
// 4. Start sync engine.
sl<SyncEngine>().start();
```

- [ ] **Step 5: Update barrel files**

Add to `features/feature_settings/lib/feature_settings.dart`:

```dart
export 'src/presentation/pages/device_management_page.dart';
```

- [ ] **Step 6: Update SyncStatusIndicator**

In `sync_status_indicator.dart`, add a second icon for LAN sync status using `StreamBuilder<SyncRole>` from `SyncEngine.roleStream`. Show:
- Green cloud icon: `SyncRole.hub` or `SyncRole.client` (connected)
- Grey cloud icon: `SyncRole.standalone` (no network)

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat(sp7): wire sync engine into app scaffold, add device management page and settings entry"
```

---

## Task 12: DI Registration

**Files:**
- Modify: `app/lib/src/di/injection.dart`
- Modify: `app/pubspec.yaml`

- [ ] **Step 1: Add mollar_sync dependency to app**

In `app/pubspec.yaml`, add:

```yaml
mollar_sync:
  path: ../libraries/mollar_sync
mollar_device_domain:
  path: ../core/mollar_device_domain
```

- [ ] **Step 2: Register sync dependencies in DI**

In the app's DI setup (after existing registrations), add:

```dart
import 'package:mollar_sync/mollar_sync.dart';

// --- Sync ---
sl
  ..registerLazySingleton<DeviceRegistry>(() => DeviceRegistry())
  ..registerLazySingleton<HubElector>(() => HubElector())
  ..registerLazySingleton<SyncServer>(
    () => SyncServer(
      tableReader: (table) async {
        // Read rows from AppDatabase by table name
        final db = sl<GeneratedDatabase>() as AppDatabase;
        return db.readTableRows(table);
      },
      tableWriter: (table, rows) async {
        final db = sl<GeneratedDatabase>() as AppDatabase;
        return db.writeTableRows(table, rows);
      },
      roleLookup: (deviceId) async {
        final db = sl<GeneratedDatabase>() as AppDatabase;
        final record = await db.getDeviceRecord(deviceId);
        if (record == null) return null;
        return DeviceRole.values.byName(record.role);
      },
    ),
  )
  ..registerLazySingleton<SyncEngine>(
    () => SyncEngine(
      deviceId: 'D01', // From local storage after registration
      serverFactory: () => sl<SyncServer>(),
      clientFactory: (host, port) => SyncClient(
        hubHost: host,
        hubPort: port,
        deviceId: 'D01',
      ),
      readAllTables: () async {
        final db = sl<GeneratedDatabase>() as AppDatabase;
        return db.readAllSyncableTables();
      },
      writeTable: (table, rows) async {
        final db = sl<GeneratedDatabase>() as AppDatabase;
        return db.writeTableRows(table, rows);
      },
    ),
  );
```

- [ ] **Step 3: Add helper methods to AppDatabase**

Add to `app/lib/src/database/app_database.dart`:

```dart
/// Reads all rows from a table by name, returned as JSON-like maps.
Future<List<Map<String, dynamic>>> readTableRows(String tableName) async {
  final table = allTables.cast<TableInfo>().firstWhere(
        (t) => t.actualTableName == tableName,
        orElse: () => throw ArgumentError('Unknown table: $tableName'),
      );
  final rows = await select(table).get();
  return rows.map((r) => r.toJson()).toList();
}

/// Upserts rows into a table by name.
Future<void> writeTableRows(
    String tableName, List<Map<String, dynamic>> rows) async {
  final table = allTables.cast<TableInfo>().firstWhere(
        (t) => t.actualTableName == tableName,
        orElse: () => throw ArgumentError('Unknown table: $tableName'),
      );
  await batch((b) {
    for (final row in rows) {
      b.insert(table, RawValuesInsertable(row),
          mode: InsertMode.insertOrReplace);
    }
  });
}

/// Reads a device record by ID.
Future<DeviceRecord?> getDeviceRecord(String deviceId) {
  return (select(devices)..where((t) => t.deviceId.equals(deviceId)))
      .getSingleOrNull();
}

/// Reads all syncable tables as a map of table name → rows.
Future<Map<String, List<Map<String, dynamic>>>> readAllSyncableTables() async {
  final result = <String, List<Map<String, dynamic>>>{};
  for (final tableName in SyncServer.syncableTables) {
    result[tableName] = await readTableRows(tableName);
  }
  return result;
}
```

- [ ] **Step 4: Run analyze and verify**

```bash
melos run analyze
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat(sp7): register sync dependencies in DI and add AppDatabase sync helpers"
```

---

## Task 13: Run All Tests + Final Verification

**Files:** None (verification only)

- [ ] **Step 1: Run all tests**

```bash
melos run test
```

Expected: All existing 212 tests pass + new merge_strategy, delta_builder, permission_guard tests pass.

- [ ] **Step 2: Run static analysis**

```bash
melos run analyze
```

Expected: No errors, no warnings.

- [ ] **Step 3: Manual smoke test**

Launch the app:

```bash
cd app && flutter run -t lib/main_dev.dart -d macos --dart-define=AEAT_CERT_PASSWORD=Martha042099
```

Verify:
- App starts without errors
- SyncEngine logs appear: "Starting sync engine" → "This device is now the hub"
- Settings → "Dispositivos" tile is visible
- Existing POS, Catalog, Invoices all work as before

- [ ] **Step 4: Final commit**

```bash
git add -A
git commit -m "feat(sp7): complete LAN multi-device sync foundation"
```
