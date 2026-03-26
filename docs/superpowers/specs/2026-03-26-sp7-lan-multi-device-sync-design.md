# SP7: LAN Multi-Device Sync

**Date:** 2026-03-26
**Status:** Approved
**Sprint:** SP7

## Goal

Enable multiple tablets (up to 10+) to share data over a local network, so a business can run several checkout points simultaneously. Each device maintains its own Verifactu-compliant invoice hash chain while catalog, clients, and invoices sync across all devices.

## Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Network | LAN-only (WiFi) | No cloud costs, low latency, businesses already have WiFi |
| Topology | Elected hub with automatic failover | Resilient — if hub dies, another takes over. No single point of failure |
| Sync approach | Drift + HTTP REST (shelf) | Builds on existing tech. No new DB technology |
| Sync interval | 15-second polling | Good enough for catalog/client changes. Simple, no WebSocket complexity |
| Conflict resolution | Last-write-wins (`updatedAt`) | Catalog edits are rare and low-stakes. Simple to implement |
| Invoice chains | Per-device series prefix | Each device has independent hash chain. AEAT explicitly allows this |
| Device roles | Owner / Manager / Terminal | Businesses need permission control (stylist can't change prices) |
| Joining | 6-digit pairing code + Owner approval | Secure — random tablets on WiFi can't sneak in |

## AEAT Compliance

Per the [AEAT Verifactu FAQ](https://sede.agenciatributaria.gob.es/Sede/iva/sistemas-informaticos-facturacion-verifactu/preguntas-frecuentes/sistemas-verifactu.html):

- Independent devices qualify as separate SIF, each with its own hash chain
- Multiple series under one NIF is explicitly valid
- Each device's chain is per `(NIF, SeriesPrefix)` — fully independent
- Each device manages its own AEAT submission queue

## Architecture

### New Packages

**`libraries/mollar_sync`** — All sync concerns (HTTP server/client, mDNS discovery, merge logic):

```
libraries/mollar_sync/
├── lib/
│   ├── mollar_sync.dart              # Barrel exports
│   └── src/
│       ├── discovery/
│       │   ├── hub_elector.dart       # mDNS publish/query, bully election, heartbeat
│       │   └── device_registry.dart   # Device ID assignment, role management
│       ├── server/
│       │   ├── sync_server.dart       # shelf HTTP server (GET /delta, POST /push)
│       │   └── permission_guard.dart  # Rejects writes from unauthorized roles
│       ├── client/
│       │   ├── sync_client.dart       # HTTP polling client, push local changes
│       │   └── sync_scheduler.dart    # 15-second polling timer, backoff on failure
│       ├── engine/
│       │   ├── sync_engine.dart       # Orchestrates pull + push + merge
│       │   ├── delta_builder.dart     # Queries local DB for rows since timestamp
│       │   └── merge_strategy.dart    # Last-write-wins comparator
│       └── models/
│           ├── device_info.dart       # DeviceInfo, DeviceRole enum
│           ├── sync_delta.dart        # Delta payload (table -> row maps)
│           └── sync_manifest.dart     # Metadata: deviceId, since, tables
```

**`core/mollar_device_domain`** — Pure domain types for devices:

```
core/mollar_device_domain/
├── lib/
│   ├── mollar_device_domain.dart
│   └── src/
│       ├── entities/
│       │   └── device.dart           # Device entity (id, name, role, lastSeen)
│       └── repositories/
│           └── device_repository.dart # Interface: getDevices, updateRole, register
```

### Dependency Flow

```
app → mollar_sync, mollar_device_domain, all features, all core
mollar_sync → shelf, http, multicast_dns (external only)
core/mollar_device_domain → mollar_core (pure domain, no framework deps)
features/* → unchanged (no sync awareness)
```

Features never import `mollar_sync`. The sync engine is started in `AppScaffold` alongside `SubmissionQueueManager`.

## Hub Election & Device Discovery

### mDNS-based Discovery

Uses mDNS (Bonjour/Avahi) — the same protocol printers use. No hardcoded IPs.

### Election Algorithm (Bully Election)

1. On startup, device broadcasts mDNS query for `_mollar-hub._tcp.local`
2. If hub responds → join as client, start polling
3. If no hub found within 3 seconds → declare self as hub, start HTTP server, publish mDNS service
4. If multiple devices start simultaneously → lowest device ID wins (deterministic tiebreaker)
5. Hub publishes heartbeat every 5 seconds via mDNS TXT record

### Failover

- Clients monitor hub heartbeat. 3 missed beats (15 seconds) → hub considered dead
- Surviving devices re-elect. Lowest device ID becomes new hub
- New hub has full DB copy — can serve immediately
- Old hub reconnects as client when it comes back

## Bootstrap & Network Joining

### Phase 1 — Owner Sets Up Business (Standalone)

1. First launch → existing onboarding flow (NIF, name, address, etc.)
2. After saving BusinessConfig → device is `owner`, deviceId `D01`
3. Business gets a unique `networkId` (UUID) — stored in `BusinessConfig` and synced to all devices. This is the cryptographic identity of the network.
4. Works standalone. No sync. Exactly like today.

### Phase 2 — Owner Enables Multi-Device

1. Owner → Settings → "Dispositivos" → "Activar red local"
2. Starts mDNS hub, generates **6-digit pairing code** (shown on screen, refreshes every 60s)
3. Hub is now discoverable on LAN

### Phase 3 — New Device Joins

1. Fresh install → onboarding shows: **"Configurar negocio"** or **"Unirse a red existente"**
2. "Unirse" → scans mDNS → shows discovered businesses by name
3. User picks one → enters 6-digit pairing code
4. Owner's device shows: *"iPad Cocina quiere unirse. Asignar rol:"* → picks role
5. New device receives full DB sync, gets deviceId and series prefix
6. Device is locked to that `networkId` — can never join a different network

### Security

- No pairing code = no joining
- Once paired, device stores `networkId` locally
- Owner can revoke devices from Device Management screen

## Sync Protocol

### Delta-Based Polling

Every syncable table gets two new columns:
- `updatedAt` — millisecond timestamp, set on every INSERT/UPDATE
- `deviceOrigin` — which device created/modified the record

### Sync Cycle (every 15 seconds)

```
Client                              Hub
  |                                   |
  |-- GET /sync/delta?since=1711...-->|  Changed rows since last sync
  |                                   |
  |<-- { catalog: [...],             |  Hub returns deltas by table
  |      clients: [...],             |
  |      invoices: [...] }           |
  |                                   |
  |-- POST /sync/push               -->|  Client pushes local changes
  |   { catalog: [...],              |
  |     invoices: [...] }            |
  |                                   |
  |<-- { conflicts: [],              |  Hub merges (last-write-wins)
  |      accepted: 47 }             |
```

### Write Permissions by Role

| Data | Owner | Manager | Terminal |
|------|-------|---------|----------|
| Products, Categories | Read/Write | Read/Write | Read only |
| Clients | Read/Write | Read/Write | Read only |
| BusinessConfig | Read/Write | Read only | No access |
| Invoices | Own device's | Own device's | Own device's |
| Hash chain records | Own device's | Own device's | Own device's |
| Device management | Full control | No access | No access |

### What Does NOT Sync

- `PendingSubmissions` — each device manages its own AEAT queue
- `SyncState` — local-only tracking
- Local preferences / UI state

## Data Model Changes

### New Tables

```dart
// Registered devices
Devices {
  deviceId: Text (PK)        // "D01", "D02", ...
  deviceName: Text            // "iPad Recepción"
  role: Text                  // "owner", "manager", "terminal"
  platform: Text              // "macos", "ios", "android"
  appVersion: Text
  lastSeenAt: DateTime
  registeredAt: DateTime
}

// Local sync tracking
SyncState {
  deviceId: Text (PK)
  lastSyncedAt: DateTime      // High watermark for delta queries
}
```

### Modified Existing Tables

Two new columns on every syncable table (Products, Categories, Clients, Invoices, InvoiceLineItems, InvoiceTaxBreakdowns, InvoicePayments, InvoiceHashes, InvoiceCounters, BusinessConfig):

```dart
updatedAt: DateTime           // Set on INSERT and UPDATE
deviceOrigin: Text            // Device ID that created/modified the row
```

### Migration Strategy

Per existing rule: destructive DB recreation during dev. No Drift migrations until final AEAT sprint.

## UI Changes

### New Screens

1. **Device Management Page** (in `feature_settings`, Owner-only) — Lists registered devices with roles, last seen, and role dropdown
2. **Device Registration Flow** — "Searching for hub..." → enter pairing code → waiting for Owner approval
3. **Modified Onboarding** — New option: "Unirse a red existente" alongside "Configurar negocio"

### Modified Components

- **`SyncStatusIndicator`** — Second icon for LAN sync status (green/orange/grey)
- **`AppScaffold`** — Hides nav items based on device role (Terminal sees POS only)
- **Settings Hub** — New "Dispositivos" entry (Owner-only)

### No Changes to Existing Feature UIs

Catalog, Clients, POS, History all work as today. Terminal devices simply see edit buttons hidden/disabled.

## Testing Strategy

### Unit Tests (in `mollar_sync`)

- `DeltaBuilder` — queries rows changed since timestamp, groups by table
- `MergeStrategy` — last-write-wins picks correct winner, handles ties
- `PermissionGuard` — rejects writes from Terminal, allows Manager/Owner
- `HubElector` — lowest deviceId wins tiebreaker, heartbeat timeout triggers re-election

### Integration Tests (in `mollar_sync`)

- Full sync cycle: push → merge → pull → DBs match
- Role enforcement: Terminal pushes product edit → 403 → DB unchanged
- Initial sync: new device joins → full snapshot → all tables populated

### Manual QA Only

- mDNS discovery (platform-dependent)
- Real multi-device over WiFi
- Hub failover timing

### Existing Tests

All 212 tests unaffected. Features don't know sync exists.