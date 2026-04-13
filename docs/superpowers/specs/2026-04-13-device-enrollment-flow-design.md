# Device Enrollment Flow — Design Spec

**Date:** 2026-04-13
**Status:** Approved for implementation

---

## 1. Problem Statement

Every fresh device auto-assigns itself as hub `D01` with `DeviceRole.owner` on first launch
(`AppScaffold._initSyncEngine()`). When two fresh devices are on the same LAN both become `D01`
hubs. The second device connects, then receives a `500 Pull failed` because the hub rejects an
external `D01` as unauthorised.

The fix: on first launch, block the sync engine from starting until the user has explicitly
chosen a device role.

---

## 2. Ubiquitous Language — Device Context

Add the following table to `DDD_RULES.md` Section 1 under a new **Device Context** heading:

| Domain Term | Code Name | Definition |
| --- | --- | --- |
| Dispositivo | `Device` | Physical device registered in the TPV network |
| Identificador de dispositivo | `DeviceId` | Non-empty device identifier (D01, D02…) — ✅ exists |
| Nombre del dispositivo | `DeviceName` | Human-readable display name — ✅ exists |
| Rol del dispositivo | `DeviceRole` | Permissions tier: `owner`, `manager`, `terminal` — ✅ exists |
| Código de emparejamiento | `PairingCode` | 6-digit numeric one-time code for terminal registration |
| TPV Principal | `DeviceRole.owner` | The device running the sync server and acting as hub |
| Terminal | `DeviceRole.terminal` | A checkout-only device syncing from the hub |
| Enrolamiento | enrollment | The first-launch process of giving a device its identity in the network |

---

## 3. Domain Layer Changes (`core/mollar_device_domain`)

The domain package receives pure domain artifacts only — value objects and events. Use cases
that require `DeviceIdService` (an app-level service) live in the app layer (Section 6), not
here. This keeps the dependency arrow correct: `app` → `mollar_device_domain`, never the
reverse.

### 3.1 New Value Object: `PairingCode`

**File:** `lib/src/value_objects/pairing_code.dart`

Validation: exactly 6 numeric digits (`^\d{6}$`). No trimming needed.

```dart
enum PairingCodeValidationError { invalidFormat }

@freezed
abstract class PairingCode with _$PairingCode {
  const factory PairingCode._(String value) = _PairingCode;

  static Either<ValidationFailure, PairingCode> create(String raw) {
    if (!RegExp(r'^\d{6}$').hasMatch(raw)) {
      return Left(ValidationFailure(PairingCodeValidationError.invalidFormat));
    }
    return Right(PairingCode._(raw));
  }

  static PairingCode fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

Export from `mollar_device_domain.dart` barrel.

### 3.2 New Domain Events

**File:** `lib/src/events/hub_registered.dart`

```dart
class HubRegistered extends DomainEvent {
  final DeviceId deviceId;
  final DeviceName deviceName;
  // aggregateId = deviceId.value, aggregateType = 'Device'
}
```

**File:** `lib/src/events/terminal_paired.dart`

```dart
class TerminalPaired extends DomainEvent {
  final DeviceId deviceId;
  final DeviceName deviceName;
  final String hubHost; // informational only, not part of the hash chain
}
```

Both follow the existing `DomainEvent` pattern from `mollar_core`. Published from their
respective use cases, not from BLoCs or pages.

---

## 4. App-Layer Use Cases (`app/lib/src/device_enrollment/use_cases/`)

Use cases live in the app layer (not in `mollar_device_domain`) because they depend on
`DeviceIdService`, an app-level infrastructure service. They still use domain types from
`mollar_device_domain` and publish domain events via `EventBus`.

### 4.1 `RegisterHubUseCase`

**File:** `app/lib/src/device_enrollment/use_cases/register_hub_use_case.dart`

Params: `deviceName` (String), `platform`, `appVersion`.

Workflow:

1. Create `DeviceId.fromTrusted('D01')` — D01 is the well-known hub identifier.
2. Validate `DeviceName.create(deviceName)` — return `ValidationFailure` if invalid.
3. Call `DeviceRepository.registerDevice(deviceId: 'D01', role: DeviceRole.owner, ...)`.
4. Call `DeviceIdService.save('D01')` to persist locally.
5. Publish `HubRegistered` via `EventBus`.
6. Return `Right(DeviceId)` on success.

### 4.2 `EnrollAsTerminalUseCase`

**File:** `app/lib/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart`

Params: `DeviceInfo deviceInfo` (returned by the hub's `/sync/pair` endpoint).

Workflow:

1. Validate `DeviceId.create(deviceInfo.deviceId)` — return `ValidationFailure` if malformed.
2. Validate `DeviceName.create(deviceInfo.deviceName)`.
3. Call `DeviceIdService.save(deviceInfo.deviceId)` to persist locally.
4. Publish `TerminalPaired` via `EventBus`.
5. Return `Right(DeviceId)` on success.

Note: the hub already registered this device in its own `DeviceRepository` during the pairing
handshake. The terminal only needs to persist its own assigned ID locally — it does NOT call
`DeviceRepository.registerDevice()` on its own DB.

---

## 5. Presentation Layer — `PairingPage` Fix

### 5.1 New `FormzInput`: `PairingCodeInput`

**File:** `features/feature_settings/lib/src/presentation/form/inputs/pairing_code_input.dart`

```dart
class PairingCodeInput extends FormzInput<String, PairingCodeValidationError> {
  const PairingCodeInput.pure() : super.pure('');
  const PairingCodeInput.dirty(super.value) : super.dirty();

  @override
  PairingCodeValidationError? validator(String value) =>
      PairingCode.create(value).fold(
        (f) => f.code as PairingCodeValidationError,
        (_) => null,
      );
}
```

### 5.2 `PairingPage` changes

Remove the raw `code.length != 6` guard from `_pair()`. Replace with validation via
`PairingCodeInput` being dirty-validated on submit. The `_pair()` method proceeds only when
the input is valid per `PairingCodeInput`.

The `deviceId: 'unassigned'` literal passed to `SyncClient` in `_pair()` remains — it is
intentional (the client has no ID yet; the hub assigns one). Add a comment to make this
explicit.

---

## 6. Router Layer (`app/`)

### 6.1 New `DeviceEnrollmentGuard`

**File:** `app/lib/src/router/device_enrollment_guard.dart`

Mirrors `OnboardingGuard`. Checks `DeviceIdService.load()` at boot.

```dart
class DeviceEnrollmentGuard extends ChangeNotifier {
  DeviceEnrollmentGuard({required DeviceIdService deviceIdService});

  bool get isEnrolled;  // true when DeviceIdService has a non-null ID
  bool get hasChecked;

  Future<void> check();  // called at boot alongside OnboardingGuard.check()
  void markEnrolled();   // called by hub path AND by InitialSyncPage on success
}
```

Registered as a singleton in DI. `check()` is called before `runApp`, alongside
`onboardingGuard.check()`.

### 6.2 Router `refreshListenable` and redirect chain

Replace the single `refreshListenable: guard` with:

```dart
refreshListenable: Listenable.merge([deviceEnrollmentGuard, onboardingGuard]),
```

Updated redirect (evaluated top-to-bottom):

```dart
redirect: (context, state) {
  final location = state.matchedLocation;
  final onEnrollment = location.startsWith('/device-enrollment');
  final onSettings   = location.startsWith(SettingsRoutes.basePath);
  final onDevSeed    = location == '/dev-seed';

  // Step 1: device must be enrolled first
  if (!deviceEnrollmentGuard.isEnrolled && !onEnrollment && !onDevSeed) {
    return '/device-enrollment';
  }

  // Step 2: business config must be saved (existing logic)
  if (!onboardingGuard.isConfigured && !onSettings && !onDevSeed && !onEnrollment) {
    return config.environment == AppEnvironment.dev
        ? '/dev-seed'
        : '${SettingsRoutes.basePath}/${SettingsRoutes.businessPath}';
  }

  return null;
},
```

### 6.3 New routes

All three routes are exempt from both guards via the `onEnrollment` flag above.

```text
/device-enrollment           → DeviceEnrollmentPage
/device-enrollment/pairing   → PairingPage(onPaired: ...)   ← reuses existing widget
/device-enrollment/syncing   → InitialSyncPage
```

Routes are defined inline in `app_router.dart`, not in `feature_settings`, because they
coordinate app-level singletons (guards, `SyncEngineInitializer`).

---

## 7. New Pages (`app/lib/src/device_enrollment/`)

### 7.1 `DeviceEnrollmentPage`

Two prominent choices (e.g., full-width cards).

**"Este es el TPV principal"** (hub path):

1. Calls `sl<RegisterHubUseCase>()` with `deviceName: 'Principal'`, current platform, app version.
2. On `Right`: calls `sl<SyncEngineInitializer>().initialize(DeviceId.fromTrusted('D01'))`.
3. Calls `deviceEnrollmentGuard.markEnrolled()` → router re-evaluates → goes to `/settings/business`.
4. On `Left(Failure)`: shows an error snackbar, does not advance.

No BLoC needed — one-shot action. Manage a single `_isLoading` bool via `setState` to disable
the button during the use case call.

**"Conectar a un TPV existente"** (terminal path):

1. `context.push('/device-enrollment/pairing')`.

### 7.2 `InitialSyncPage`

Shown to terminal devices only, immediately after pairing completes.

**On mount:**

1. Call `sl<SyncEngine>().syncNow()` — triggers an immediate pull instead of waiting 15 s
   (requires `syncNow()` on `SyncEngine`, see Section 8.2).
2. Start a `Timer.periodic(const Duration(seconds: 2))` polling
   `sl<BusinessConfigRepository>().getConfig()`.

**On config non-null:** cancel timer → `onboardingGuard.markConfigured()` →
`deviceEnrollmentGuard.markEnrolled()` → router sends to POS (`/`).

**On 90 s timeout:** cancel timer and show an error state with a **"Reintentar"** button that
calls `syncNow()` again and resets the poll timer.

No BLoC needed. `StatefulWidget` with a single `_isTimedOut` bool managed via `setState`.

---

## 8. Infrastructure Changes

### 8.1 New `SyncEngineInitializer`

**File:** `app/lib/src/sync/sync_engine_initializer.dart`

Extracts `_buildSyncEngine()` from `AppScaffoldState` into a DI-registered service so both the
hub path and the post-pairing path can call it without duplicating the factory code.

```dart
class SyncEngineInitializer {
  SyncEngineInitializer({
    required AppTableSyncAdapter adapter,
    required DeviceRegistry deviceRegistry,
    required DeviceRepository deviceRepository,
  });

  Future<void> initialize(DeviceId deviceId) async {
    final engine = _build(deviceId.value);
    sl.registerSingleton<SyncEngine>(engine);
    await engine.start();
  }

  SyncEngine _build(String deviceId) { /* current _buildSyncEngine logic */ }
}
```

Registered as a lazy singleton in DI.

### 8.2 `SyncEngine.syncNow()` addition

Add one public method to `core/mollar_sync/lib/src/engine/sync_engine.dart`:

```dart
/// Triggers an immediate sync cycle outside the scheduler interval.
/// No-op if this device is not in client role.
Future<void> syncNow() async => _scheduler?.syncNow();
```

### 8.3 `AppScaffold._initSyncEngine()` simplification

```dart
Future<void> _initSyncEngine() async {
  final deviceId = await sl<DeviceIdService>().load();
  if (deviceId == null) return; // DeviceEnrollmentGuard is blocking routing
  await sl<SyncEngineInitializer>().initialize(DeviceId.fromTrusted(deviceId));
  AppLogger.instance.info('SyncEngine started as $deviceId', tag: 'AppScaffold');
}
```

The D01 auto-assignment block is removed entirely.

### 8.4 `app_router.dart` `onPaired` callback update

```dart
onPaired: (deviceInfo) async {
  final result = await sl<EnrollAsTerminalUseCase>()(deviceInfo);
  await result.fold(
    (failure) async => AppLogger.instance.warning('Enrolment failed: $failure'),
    (deviceId) async {
      await sl<SyncEngineInitializer>().initialize(deviceId);
      AppRouter.router.go('/device-enrollment/syncing');
    },
  );
},
```

---

## 9. DI Registration Order

Add to `app/lib/src/di/injection.dart`, before feature registrations:

```dart
sl.registerLazySingleton<SyncEngineInitializer>(() => SyncEngineInitializer(
  adapter: sl(),
  deviceRegistry: sl(),
  deviceRepository: sl(),
));

sl.registerLazySingleton<RegisterHubUseCase>(() => RegisterHubUseCase(
  deviceRepository: sl(),
  deviceIdService: sl(),
  eventBus: sl(),
));

sl.registerLazySingleton<EnrollAsTerminalUseCase>(() => EnrollAsTerminalUseCase(
  deviceIdService: sl(),
  eventBus: sl(),
));

sl.registerSingleton<DeviceEnrollmentGuard>(DeviceEnrollmentGuard(
  deviceIdService: sl(),
));
```

`DeviceEnrollmentGuard.check()` is called in `main.dart` alongside `onboardingGuard.check()`.

---

## 10. Testing

| Layer | What to test |
| --- | --- |
| `PairingCode` VO | `create('')` → failure; `create('12345')` → failure (5 digits); `create('123456')` → success; `create('1234567')` → failure |
| `RegisterHubUseCase` | Success path registers D01/owner + saves ID + publishes `HubRegistered`; repo failure propagates as `Left` |
| `EnrollAsTerminalUseCase` | Success path saves deviceId + publishes `TerminalPaired`; malformed deviceId returns `Left` |
| `DeviceEnrollmentGuard` | `check()` with null ID → `isEnrolled = false`; with stored ID → `isEnrolled = true`; `markEnrolled()` notifies listeners |
| `AppRouter` redirect | `isEnrolled=false, isConfigured=false` → `/device-enrollment`; `isEnrolled=true, isConfigured=false` → `/settings/business`; both true → `null` |
| `PairingCodeInput` | dirty `'abc'` → invalid; dirty `'123456'` → valid; pure → valid |

---

## 11. Out of Scope

- **`DeviceRegistry` relocation:** generating/validating pairing codes and assigning device IDs
  is domain logic currently living in `core/mollar_sync` (infrastructure). It should move to
  `mollar_device_domain`. Tracked as tech debt; not changed in this feature.
- **`DeviceRepository.registerDevice()` VO params:** method signature takes raw `String` instead
  of `DeviceId`/`DeviceName` VOs. Tech debt; out of scope.
- **Hub "Dispositivos" screen pairing code UX:** unchanged.
- **Manager role:** `DeviceRole.manager` is defined but not used in enrollment. A terminal that
  needs manager rights must be promoted after pairing from the hub's Dispositivos screen.
