# Device Enrollment Flow — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the first-launch auto-assign-D01 bug with an explicit hub-vs-terminal choice screen, routing terminals through the existing `PairingPage` and blocking both paths on an initial sync screen until `BusinessConfig` arrives from the hub.

**Architecture:** A new `DeviceEnrollmentGuard` (mirrors `OnboardingGuard`) blocks all routes until `DeviceIdService` has a stored ID. The router redirect chain checks enrollment first, then business config. Two new app-level use cases (`RegisterHubUseCase`, `EnrollAsTerminalUseCase`) handle the domain orchestration. A new `SyncEngineInitializer` service extracts the engine-building logic out of `AppScaffold` so both paths can share it.

**Tech Stack:** Flutter, get_it, go_router, fpdart, formz, mocktail (tests), Drift (already wired), mollar_device_domain, mollar_sync.

---

## File Map

### New files

| File | Purpose |
| --- | --- |
| `core/mollar_device_domain/lib/src/value_objects/pairing_code.dart` | `PairingCode` VO — 6-digit numeric string |
| `core/mollar_device_domain/lib/src/events/hub_registered.dart` | `HubRegistered` domain event |
| `core/mollar_device_domain/lib/src/events/terminal_paired.dart` | `TerminalPaired` domain event |
| `core/mollar_device_domain/test/value_objects/pairing_code_test.dart` | VO tests |
| `core/mollar_device_domain/test/events/device_events_test.dart` | Event tests |
| `features/feature_settings/lib/src/presentation/form/inputs/pairing_code_input.dart` | `PairingCodeInput` FormzInput |
| `features/feature_settings/test/presentation/form/inputs/pairing_code_input_test.dart` | Input tests |
| `app/lib/src/device_enrollment/use_cases/register_hub_use_case.dart` | Hub enrollment use case |
| `app/lib/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart` | Terminal enrollment use case |
| `app/test/device_enrollment/use_cases/register_hub_use_case_test.dart` | Use case test |
| `app/test/device_enrollment/use_cases/enroll_as_terminal_use_case_test.dart` | Use case test |
| `app/lib/src/sync/sync_engine_initializer.dart` | Extracts engine-build logic from AppScaffold |
| `app/lib/src/router/device_enrollment_guard.dart` | First-launch router guard |
| `app/test/router/device_enrollment_guard_test.dart` | Guard tests |
| `app/lib/src/device_enrollment/device_enrollment_page.dart` | Hub-vs-terminal choice screen |
| `app/lib/src/device_enrollment/initial_sync_page.dart` | Blocking sync-wait screen for terminals |

### Modified files

| File | What changes |
| --- | --- |
| `core/mollar_device_domain/lib/mollar_device_domain.dart` | Export three new artifacts |
| `core/mollar_sync/lib/src/engine/sync_engine.dart` | Add `syncNow()` public method |
| `core/mollar_l10n/l10n/strings.csv` | Add enrollment + initial-sync string keys |
| `features/feature_settings/pubspec.yaml` | Add `formz: any` |
| `features/feature_settings/lib/src/presentation/pages/pairing_page.dart` | Use `PairingCodeInput`, add comment for `'unassigned'` |
| `app/lib/src/scaffold/app_scaffold.dart` | Simplify `_initSyncEngine()`, remove D01 block |
| `app/lib/src/router/app_router.dart` | Two-guard redirect, new routes, updated `onPaired` |
| `app/lib/src/di/injection.dart` | Register new singletons |
| `app/lib/src/bootstrap.dart` | Call `DeviceEnrollmentGuard.check()` before `runApp` |
| `app/lib/src/events/register_domain_events.dart` | Register `HubRegistered` + `TerminalPaired` |
| `docs/DDD_RULES.md` | Add Device context glossary |

---

## Task 1: `PairingCode` value object

**Files:**

- Create: `core/mollar_device_domain/lib/src/value_objects/pairing_code.dart`
- Create: `core/mollar_device_domain/test/value_objects/pairing_code_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// core/mollar_device_domain/test/value_objects/pairing_code_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  group('PairingCode.create()', () {
    test('returns Right for exactly 6 digits', () {
      expect(PairingCode.create('123456').isRight(), isTrue);
    });

    test('preserves the raw value on success', () {
      final code = PairingCode.create('654321').getOrElse((_) => throw Exception());
      expect(code.value, '654321');
    });

    test('returns Left for empty string', () {
      expect(PairingCode.create('').isLeft(), isTrue);
    });

    test('returns Left for 5 digits', () {
      expect(PairingCode.create('12345').isLeft(), isTrue);
    });

    test('returns Left for 7 digits', () {
      expect(PairingCode.create('1234567').isLeft(), isTrue);
    });

    test('returns Left for non-numeric chars', () {
      expect(PairingCode.create('12345a').isLeft(), isTrue);
    });

    test('returns Left for a string with spaces', () {
      expect(PairingCode.create('123 56').isLeft(), isTrue);
    });
  });

  group('PairingCode.fromTrusted()', () {
    test('returns instance for valid value', () {
      expect(PairingCode.fromTrusted('123456').value, '123456');
    });

    test('throws StateError for invalid value', () {
      expect(() => PairingCode.fromTrusted('bad'), throwsA(isA<StateError>()));
    });
  });
}
```

- [ ] **Step 2: Run test — expect compile failure (type not found)**

```bash
cd core/mollar_device_domain && flutter test test/value_objects/pairing_code_test.dart
```

Expected: error `Target of URI doesn't exist: 'package:mollar_device_domain/mollar_device_domain.dart'` or `PairingCode` not found.

- [ ] **Step 3: Implement `PairingCode`**

```dart
// core/mollar_device_domain/lib/src/value_objects/pairing_code.dart
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'pairing_code.freezed.dart';

enum PairingCodeValidationError { invalidFormat }

@freezed
abstract class PairingCode with _$PairingCode {
  const factory PairingCode._(String value) = _PairingCode;

  static Either<ValidationFailure, PairingCode> create(String raw) {
    if (!RegExp(r'^\d{6}$').hasMatch(raw)) {
      return const Left(
        ValidationFailure(PairingCodeValidationError.invalidFormat),
      );
    }
    return Right(PairingCode._(raw));
  }

  static PairingCode fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
```

- [ ] **Step 4: Generate the freezed file**

```bash
cd core/mollar_device_domain && dart run build_runner build --delete-conflicting-outputs
```

Expected: `pairing_code.freezed.dart` is created.

- [ ] **Step 5: Export from barrel**

In `core/mollar_device_domain/lib/mollar_device_domain.dart`, add:

```dart
export 'src/value_objects/pairing_code.dart';
```

- [ ] **Step 6: Run test — expect green**

```bash
cd core/mollar_device_domain && flutter test test/value_objects/pairing_code_test.dart
```

Expected: 9 tests pass.

- [ ] **Step 7: Commit**

```bash
git add core/mollar_device_domain/
git commit -m "feat(device): add PairingCode value object with 6-digit validation"
```

---

## Task 2: `HubRegistered` and `TerminalPaired` domain events

**Files:**

- Create: `core/mollar_device_domain/lib/src/events/hub_registered.dart`
- Create: `core/mollar_device_domain/lib/src/events/terminal_paired.dart`
- Create: `core/mollar_device_domain/test/events/device_events_test.dart`

- [ ] **Step 1: Implement `HubRegistered`**

```dart
// core/mollar_device_domain/lib/src/events/hub_registered.dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/src/value_objects/device_id.dart';
import 'package:mollar_device_domain/src/value_objects/device_name.dart';

class HubRegistered extends DomainEvent {
  HubRegistered({
    required this.deviceId,
    required this.deviceName,
  }) : super(aggregateId: deviceId.value, aggregateType: 'Device');

  HubRegistered.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required String rawDeviceId,
    required String rawDeviceName,
  })  : deviceId = DeviceId.fromTrusted(rawDeviceId),
        deviceName = DeviceName.fromTrusted(rawDeviceName),
        super.reconstruct();

  final DeviceId deviceId;
  final DeviceName deviceName;

  @override
  String get eventType => 'HubRegistered';

  @override
  Map<String, dynamic> toPayload() => {
        'deviceId': deviceId.value,
        'deviceName': deviceName.value,
      };
}
```

- [ ] **Step 2: Implement `TerminalPaired`**

```dart
// core/mollar_device_domain/lib/src/events/terminal_paired.dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/src/value_objects/device_id.dart';
import 'package:mollar_device_domain/src/value_objects/device_name.dart';

class TerminalPaired extends DomainEvent {
  TerminalPaired({
    required this.deviceId,
    required this.deviceName,
  }) : super(aggregateId: deviceId.value, aggregateType: 'Device');

  TerminalPaired.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required String rawDeviceId,
    required String rawDeviceName,
  })  : deviceId = DeviceId.fromTrusted(rawDeviceId),
        deviceName = DeviceName.fromTrusted(rawDeviceName),
        super.reconstruct();

  final DeviceId deviceId;
  final DeviceName deviceName;

  @override
  String get eventType => 'TerminalPaired';

  @override
  Map<String, dynamic> toPayload() => {
        'deviceId': deviceId.value,
        'deviceName': deviceName.value,
      };
}
```

- [ ] **Step 3: Write event tests**

```dart
// core/mollar_device_domain/test/events/device_events_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  final id = DeviceId.fromTrusted('D01');
  final name = DeviceName.fromTrusted('Principal');

  group('HubRegistered', () {
    test('eventType is HubRegistered', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      expect(event.eventType, 'HubRegistered');
    });

    test('aggregateId is the deviceId value', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      expect(event.aggregateId, 'D01');
    });

    test('aggregateType is Device', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      expect(event.aggregateType, 'Device');
    });

    test('toPayload contains deviceId and deviceName', () {
      final event = HubRegistered(deviceId: id, deviceName: name);
      final payload = event.toPayload();
      expect(payload['deviceId'], 'D01');
      expect(payload['deviceName'], 'Principal');
    });

    test('reconstruct round-trips correctly', () {
      final original = HubRegistered(deviceId: id, deviceName: name);
      final reconstructed = HubRegistered.reconstruct(
        eventId: original.eventId,
        aggregateId: original.aggregateId,
        aggregateType: original.aggregateType,
        occurredAt: original.occurredAt,
        rawDeviceId: 'D01',
        rawDeviceName: 'Principal',
      );
      expect(reconstructed.eventId, original.eventId);
      expect(reconstructed.deviceId.value, 'D01');
    });
  });

  group('TerminalPaired', () {
    final terminalId = DeviceId.fromTrusted('D02');
    final terminalName = DeviceName.fromTrusted('Caja 2');

    test('eventType is TerminalPaired', () {
      final event = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      expect(event.eventType, 'TerminalPaired');
    });

    test('aggregateId is the deviceId value', () {
      final event = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      expect(event.aggregateId, 'D02');
    });

    test('toPayload contains deviceId and deviceName', () {
      final event = TerminalPaired(deviceId: terminalId, deviceName: terminalName);
      final payload = event.toPayload();
      expect(payload['deviceId'], 'D02');
      expect(payload['deviceName'], 'Caja 2');
    });
  });
}
```

- [ ] **Step 4: Export from barrel**

In `core/mollar_device_domain/lib/mollar_device_domain.dart`, add:

```dart
export 'src/events/hub_registered.dart';
export 'src/events/terminal_paired.dart';
```

- [ ] **Step 5: Run tests**

```bash
cd core/mollar_device_domain && flutter test test/events/device_events_test.dart
```

Expected: 9 tests pass.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_device_domain/
git commit -m "feat(device): add HubRegistered and TerminalPaired domain events"
```

---

## Task 3: l10n keys for enrollment screens

**Files:**

- Modify: `core/mollar_l10n/l10n/strings.csv`

- [ ] **Step 1: Add string rows to the CSV**

Open `core/mollar_l10n/l10n/strings.csv` and append the following rows at the end of the file (before any trailing newline). The format is `key,es,en,ca`:

```csv
enrollmentTitle,¿Cómo es este dispositivo?,How is this device?,Com és aquest dispositiu?
enrollmentHubTitle,Este es el TPV principal,This is the main POS,Aquest és el TPV principal
enrollmentHubSubtitle,Gestiona el catálogo y la sincronización,Manages catalog and sync,Gestiona el catàleg i la sincronització
enrollmentTerminalTitle,Conectar a un TPV existente,Connect to an existing POS,Connectar a un TPV existent
enrollmentTerminalSubtitle,Usa los datos del TPV principal,Uses data from the main POS,Utilitza les dades del TPV principal
initialSyncTitle,Sincronizando...,Syncing...,Sincronitzant...
initialSyncMessage,Descargando datos del TPV principal...,Downloading data from main POS...,Descarregant dades del TPV principal...
initialSyncTimeout,No se pudo conectar al TPV principal,Could not connect to main POS,No s'ha pogut connectar al TPV principal
initialSyncRetry,Reintentar,Retry,Tornar a intentar
```

- [ ] **Step 2: Regenerate l10n**

```bash
melos run l10n
```

Expected: `app_localizations.dart` regenerated; no errors.

- [ ] **Step 3: Verify the new keys exist**

```bash
grep -n "enrollmentTitle\|initialSyncTitle" app/lib/src/l10n/app_localizations_es.dart
```

Expected: both keys found.

- [ ] **Step 4: Commit**

```bash
git add core/mollar_l10n/
git commit -m "feat(l10n): add enrollment and initial-sync string keys"
```

---

## Task 4: `PairingCodeInput` + `PairingPage` fix

**Files:**

- Modify: `features/feature_settings/pubspec.yaml`
- Create: `features/feature_settings/lib/src/presentation/form/inputs/pairing_code_input.dart`
- Create: `features/feature_settings/test/presentation/form/inputs/pairing_code_input_test.dart`
- Modify: `features/feature_settings/lib/src/presentation/pages/pairing_page.dart`

- [ ] **Step 1: Add `formz` to `feature_settings` pubspec**

In `features/feature_settings/pubspec.yaml`, add `formz: any` under `dependencies` (after `fpdart`):

```yaml
  fpdart: ^1.1.0
  formz: any
```

Then run:

```bash
melos bootstrap
```

- [ ] **Step 2: Write the failing `PairingCodeInput` test**

```dart
// features/feature_settings/test/presentation/form/inputs/pairing_code_input_test.dart
import 'package:feature_settings/src/presentation/form/inputs/pairing_code_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  group('PairingCodeInput', () {
    test('pure state is valid', () {
      expect(const PairingCodeInput.pure().isValid, isTrue);
    });

    test('dirty with valid 6-digit code is valid', () {
      expect(PairingCodeInput.dirty('123456').isValid, isTrue);
    });

    test('dirty with 5 digits is invalid', () {
      expect(PairingCodeInput.dirty('12345').isValid, isFalse);
    });

    test('dirty with non-numeric chars is invalid', () {
      expect(PairingCodeInput.dirty('12345a').isValid, isFalse);
    });

    test('dirty invalid input returns invalidFormat error', () {
      expect(
        PairingCodeInput.dirty('bad').error,
        PairingCodeValidationError.invalidFormat,
      );
    });

    test('dirty valid input returns null error', () {
      expect(PairingCodeInput.dirty('999999').error, isNull);
    });
  });
}
```

- [ ] **Step 3: Run — expect compile failure**

```bash
cd features/feature_settings && flutter test test/presentation/form/inputs/pairing_code_input_test.dart
```

Expected: `PairingCodeInput` not found.

- [ ] **Step 4: Implement `PairingCodeInput`**

```dart
// features/feature_settings/lib/src/presentation/form/inputs/pairing_code_input.dart
import 'package:formz/formz.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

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

- [ ] **Step 5: Run — expect green**

```bash
cd features/feature_settings && flutter test test/presentation/form/inputs/pairing_code_input_test.dart
```

Expected: 6 tests pass.

- [ ] **Step 6: Update `PairingPage` — remove raw-length guard, add comment**

In `features/feature_settings/lib/src/presentation/pages/pairing_page.dart`:

Replace (lines ~53-54):

```dart
    final code = _codeController.text.trim();
    if (code.length != 6) return;
```

With:

```dart
    final code = _codeController.text.trim();
    if (PairingCodeInput.dirty(code).isNotValid) return;
```

Add the import at the top of the file:

```dart
import 'package:feature_settings/src/presentation/form/inputs/pairing_code_input.dart';
```

Also find the line with `deviceId: 'unassigned'` (around line 62) and add a comment above it:

```dart
    final client = SyncClient(
      // 'unassigned' is intentional: the hub assigns the real ID during pairing.
      hubHost: hub.host,
      hubPort: hub.port,
      deviceId: 'unassigned',
    );
```

- [ ] **Step 7: Run analysis**

```bash
cd features/feature_settings && flutter analyze
```

Expected: no errors.

- [ ] **Step 8: Commit**

```bash
git add features/feature_settings/
git commit -m "feat(settings): add PairingCodeInput VO wrapper; remove raw-length guard from PairingPage"
```

---

## Task 5: `RegisterHubUseCase`

**Files:**

- Create: `app/lib/src/device_enrollment/use_cases/register_hub_use_case.dart`
- Create: `app/test/device_enrollment/use_cases/register_hub_use_case_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// app/test/device_enrollment/use_cases/register_hub_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/register_hub_use_case.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class MockDeviceRepository extends Mock implements DeviceRepository {}
class MockDeviceIdService extends Mock implements DeviceIdService {}
class MockEventBus extends Mock implements EventBus {}

void main() {
  late MockDeviceRepository mockDeviceRepo;
  late MockDeviceIdService mockIdService;
  late MockEventBus mockEventBus;
  late RegisterHubUseCase sut;

  setUp(() {
    mockDeviceRepo = MockDeviceRepository();
    mockIdService = MockDeviceIdService();
    mockEventBus = MockEventBus();
    sut = RegisterHubUseCase(
      deviceRepository: mockDeviceRepo,
      deviceIdService: mockIdService,
      eventBus: mockEventBus,
    );
  });

  setUpAll(() {
    registerFallbackValue(HubRegistered(
      deviceId: DeviceId.fromTrusted('D01'),
      deviceName: DeviceName.fromTrusted('Principal'),
    ));
  });

  const params = RegisterHubParams(platform: 'macos', appVersion: '1.0.0');

  test('registers D01/owner in DeviceRepository', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(params);

    verify(() => mockDeviceRepo.registerDevice(
          deviceId: 'D01',
          deviceName: 'Principal',
          role: DeviceRole.owner,
          platform: 'macos',
          appVersion: '1.0.0',
        )).called(1);
  });

  test('saves D01 to DeviceIdService on success', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(params);

    verify(() => mockIdService.save('D01')).called(1);
  });

  test('publishes HubRegistered event on success', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(params);

    verify(() => mockEventBus.publish(any<HubRegistered>())).called(1);
  });

  test('returns Right(DeviceId D01) on success', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Right(null));
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    final result = await sut(params);

    expect(result.isRight(), isTrue);
    expect(result.getOrElse((_) => throw Exception()).value, 'D01');
  });

  test('returns Left when DeviceRepository fails', () async {
    when(() => mockDeviceRepo.registerDevice(
          deviceId: any(named: 'deviceId'),
          deviceName: any(named: 'deviceName'),
          role: any(named: 'role'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => const Left(CacheFailure('DB error')));

    final result = await sut(params);

    expect(result.isLeft(), isTrue);
    verifyNever(() => mockIdService.save(any()));
    verifyNever(() => mockEventBus.publish(any()));
  });
}
```

- [ ] **Step 2: Run — expect compile failure**

```bash
cd app && flutter test test/device_enrollment/use_cases/register_hub_use_case_test.dart
```

Expected: `RegisterHubUseCase` not found.

- [ ] **Step 3: Implement `RegisterHubUseCase`**

```dart
// app/lib/src/device_enrollment/use_cases/register_hub_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class RegisterHubParams {
  const RegisterHubParams({
    required this.platform,
    required this.appVersion,
  });

  final String platform;
  final String appVersion;
}

class RegisterHubUseCase extends UseCase<DeviceId, RegisterHubParams> {
  RegisterHubUseCase({
    required DeviceRepository deviceRepository,
    required DeviceIdService deviceIdService,
    required EventBus eventBus,
  })  : _deviceRepository = deviceRepository,
        _deviceIdService = deviceIdService,
        _eventBus = eventBus;

  final DeviceRepository _deviceRepository;
  final DeviceIdService _deviceIdService;
  final EventBus _eventBus;

  static const _hubId = 'D01';
  static const _hubName = 'Principal';

  @override
  Future<Either<Failure, DeviceId>> execute(RegisterHubParams params) async {
    final result = await _deviceRepository.registerDevice(
      deviceId: _hubId,
      deviceName: _hubName,
      role: DeviceRole.owner,
      platform: params.platform,
      appVersion: params.appVersion,
    );

    return result.fold(
      Left.new,
      (_) async {
        await _deviceIdService.save(_hubId);
        await _eventBus.publish(
          HubRegistered(
            deviceId: DeviceId.fromTrusted(_hubId),
            deviceName: DeviceName.fromTrusted(_hubName),
          ),
        );
        return Right(DeviceId.fromTrusted(_hubId));
      },
    );
  }
}
```

- [ ] **Step 4: Run — expect green**

```bash
cd app && flutter test test/device_enrollment/use_cases/register_hub_use_case_test.dart
```

Expected: 5 tests pass.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/device_enrollment/ app/test/device_enrollment/
git commit -m "feat(enrollment): add RegisterHubUseCase with D01/owner registration"
```

---

## Task 6: `EnrollAsTerminalUseCase`

**Files:**

- Create: `app/lib/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart`
- Create: `app/test/device_enrollment/use_cases/enroll_as_terminal_use_case_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// app/test/device_enrollment/use_cases/enroll_as_terminal_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class MockDeviceIdService extends Mock implements DeviceIdService {}
class MockEventBus extends Mock implements EventBus {}

const _validInfo = DeviceInfo(
  deviceId: 'D02',
  deviceName: 'Caja 2',
  role: DeviceRole.terminal,
  platform: 'android',
  appVersion: '1.0.0',
);

void main() {
  late MockDeviceIdService mockIdService;
  late MockEventBus mockEventBus;
  late EnrollAsTerminalUseCase sut;

  setUp(() {
    mockIdService = MockDeviceIdService();
    mockEventBus = MockEventBus();
    sut = EnrollAsTerminalUseCase(
      deviceIdService: mockIdService,
      eventBus: mockEventBus,
    );
  });

  setUpAll(() {
    registerFallbackValue(TerminalPaired(
      deviceId: DeviceId.fromTrusted('D02'),
      deviceName: DeviceName.fromTrusted('Caja 2'),
    ));
  });

  test('saves assigned deviceId to DeviceIdService', () async {
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(_validInfo);

    verify(() => mockIdService.save('D02')).called(1);
  });

  test('publishes TerminalPaired event', () async {
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    await sut(_validInfo);

    verify(() => mockEventBus.publish(any<TerminalPaired>())).called(1);
  });

  test('returns Right(DeviceId) on success', () async {
    when(() => mockIdService.save(any())).thenAnswer((_) async {});
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    final result = await sut(_validInfo);

    expect(result.isRight(), isTrue);
    expect(result.getOrElse((_) => throw Exception()).value, 'D02');
  });

  test('returns Left for empty deviceId', () async {
    const badInfo = DeviceInfo(
      deviceId: '',
      deviceName: 'Caja',
      role: DeviceRole.terminal,
      platform: 'android',
      appVersion: '1.0.0',
    );

    final result = await sut(badInfo);

    expect(result.isLeft(), isTrue);
    verifyNever(() => mockIdService.save(any()));
  });
}
```

- [ ] **Step 2: Run — expect compile failure**

```bash
cd app && flutter test test/device_enrollment/use_cases/enroll_as_terminal_use_case_test.dart
```

- [ ] **Step 3: Implement `EnrollAsTerminalUseCase`**

```dart
// app/lib/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class EnrollAsTerminalUseCase extends UseCase<DeviceId, DeviceInfo> {
  EnrollAsTerminalUseCase({
    required DeviceIdService deviceIdService,
    required EventBus eventBus,
  })  : _deviceIdService = deviceIdService,
        _eventBus = eventBus;

  final DeviceIdService _deviceIdService;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, DeviceId>> execute(DeviceInfo params) async {
    final deviceIdResult = DeviceId.create(params.deviceId);
    if (deviceIdResult.isLeft()) {
      return Left(
        deviceIdResult.getLeft().getOrElse(
          () => const ValidationFailure('invalid deviceId'),
        ),
      );
    }
    final deviceId = deviceIdResult.getOrElse((_) => throw StateError('unreachable'));

    final deviceNameResult = DeviceName.create(params.deviceName);
    if (deviceNameResult.isLeft()) {
      return Left(
        deviceNameResult.getLeft().getOrElse(
          () => const ValidationFailure('invalid deviceName'),
        ),
      );
    }
    final deviceName = deviceNameResult.getOrElse((_) => throw StateError('unreachable'));

    await _deviceIdService.save(params.deviceId);
    await _eventBus.publish(
      TerminalPaired(deviceId: deviceId, deviceName: deviceName),
    );
    return Right(deviceId);
  }
}
```

- [ ] **Step 4: Run — expect green**

```bash
cd app && flutter test test/device_enrollment/use_cases/enroll_as_terminal_use_case_test.dart
```

Expected: 4 tests pass.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/device_enrollment/ app/test/device_enrollment/
git commit -m "feat(enrollment): add EnrollAsTerminalUseCase to persist pairing result"
```

---

## Task 7: Register device events in `EventDeserializerRegistry`

**Files:**

- Modify: `app/lib/src/events/register_domain_events.dart`

- [ ] **Step 1: Add `_registerDeviceEvents` and call it**

In `app/lib/src/events/register_domain_events.dart`:

1. Add the import at the top:

```dart
import 'package:mollar_device_domain/mollar_device_domain.dart';
```

2. In `buildEventDeserializerRegistry()`, add a call after `_registerInvoiceEvents`:

```dart
  _registerDeviceEvents(registry);
  return registry;
```

3. Add the new private function at the bottom of the file:

```dart
// ---------------------------------------------------------------------------
// Device Context
// ---------------------------------------------------------------------------

void _registerDeviceEvents(EventDeserializerRegistry registry) {
  registry
    ..register('HubRegistered', (stored) {
      final p = _decodePayload(stored);
      return HubRegistered.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        rawDeviceId: p['deviceId'] as String,
        rawDeviceName: p['deviceName'] as String,
      );
    })
    ..register('TerminalPaired', (stored) {
      final p = _decodePayload(stored);
      return TerminalPaired.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        rawDeviceId: p['deviceId'] as String,
        rawDeviceName: p['deviceName'] as String,
      );
    });
}
```

- [ ] **Step 2: Run analysis**

```bash
cd app && flutter analyze lib/src/events/register_domain_events.dart
```

Expected: no errors.

- [ ] **Step 3: Commit**

```bash
git add app/lib/src/events/register_domain_events.dart
git commit -m "feat(events): register HubRegistered and TerminalPaired for replay"
```

---

## Task 8: `SyncEngine.syncNow()`

**Files:**

- Modify: `core/mollar_sync/lib/src/engine/sync_engine.dart`

- [ ] **Step 1: Add the method**

In `core/mollar_sync/lib/src/engine/sync_engine.dart`, add after the `stop()` method (before `dispose()`):

```dart
  /// Triggers an immediate sync cycle outside the scheduler interval.
  ///
  /// Used by [InitialSyncPage] on mount so the first pull from the hub
  /// happens immediately instead of waiting for the 15-second timer.
  /// No-op if this device is not in client role (scheduler is null).
  Future<void> syncNow() async => _scheduler?.syncNow();
```

- [ ] **Step 2: Run analysis**

```bash
cd core/mollar_sync && flutter analyze
```

Expected: no errors.

- [ ] **Step 3: Commit**

```bash
git add core/mollar_sync/lib/src/engine/sync_engine.dart
git commit -m "feat(sync): expose syncNow() for immediate first-pull on terminal enrollment"
```

---

## Task 9: `SyncEngineInitializer`

**Files:**

- Create: `app/lib/src/sync/sync_engine_initializer.dart`

- [ ] **Step 1: Implement `SyncEngineInitializer`**

This is the exact logic currently inside `AppScaffold._buildSyncEngine()`, promoted to a DI-registered service.

```dart
// app/lib/src/sync/sync_engine_initializer.dart
import 'package:get_it/get_it.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/sync/app_table_sync_adapter.dart';

class SyncEngineInitializer {
  SyncEngineInitializer({
    required AppTableSyncAdapter adapter,
    required DeviceRegistry deviceRegistry,
    required DeviceRepository deviceRepository,
    required GetIt sl,
  })  : _adapter = adapter,
        _deviceRegistry = deviceRegistry,
        _deviceRepository = deviceRepository,
        _sl = sl;

  final AppTableSyncAdapter _adapter;
  final DeviceRegistry _deviceRegistry;
  final DeviceRepository _deviceRepository;
  final GetIt _sl;

  Future<void> initialize(DeviceId deviceId) async {
    final engine = _build(deviceId.value);
    _sl.registerSingleton<SyncEngine>(engine);
    await engine.start();
    AppLogger.instance.info(
      'SyncEngine started as ${deviceId.value}',
      tag: 'SyncEngineInitializer',
    );
  }

  SyncEngine _build(String deviceId) {
    return SyncEngine(
      deviceId: deviceId,
      serverFactory: () => SyncServer(
        tableReader: _adapter.readTable,
        tableWriter: _adapter.writeTable,
        roleLookup: (id) async {
          final result = await _deviceRepository.getDeviceById(id);
          return result.fold((_) => null, (d) => d?.role);
        },
        pairDevice: ({
          required String code,
          required String deviceName,
          required String platform,
          required String appVersion,
        }) async {
          if (!_deviceRegistry.validatePairingCode(code)) return null;
          final existingDevices =
              (await _deviceRepository.getDevices()).getOrElse((_) => []);
          final newId = _deviceRegistry.nextDeviceId(existingDevices);
          await _deviceRepository.registerDevice(
            deviceId: newId,
            deviceName: deviceName,
            role: DeviceRole.terminal,
            platform: platform,
            appVersion: appVersion,
          );
          return DeviceInfo(
            deviceId: newId,
            deviceName: deviceName,
            role: DeviceRole.terminal,
            platform: platform,
            appVersion: appVersion,
          );
        },
      ),
      clientFactory: (host, port) => SyncClient(
        hubHost: host,
        hubPort: port,
        deviceId: deviceId,
      ),
      readAllTables: _adapter.readAllSyncableTables,
      writeTable: _adapter.writeTable,
    );
  }
}
```

- [ ] **Step 2: Run analysis**

```bash
cd app && flutter analyze lib/src/sync/sync_engine_initializer.dart
```

Expected: no errors.

- [ ] **Step 3: Commit**

```bash
git add app/lib/src/sync/sync_engine_initializer.dart
git commit -m "feat(sync): extract SyncEngineInitializer so hub and terminal paths share engine build logic"
```

---

## Task 10: `DeviceEnrollmentGuard`

**Files:**

- Create: `app/lib/src/router/device_enrollment_guard.dart`
- Create: `app/test/router/device_enrollment_guard_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// app/test/router/device_enrollment_guard_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class MockDeviceIdService extends Mock implements DeviceIdService {}

void main() {
  late MockDeviceIdService mockIdService;
  late DeviceEnrollmentGuard sut;

  setUp(() {
    mockIdService = MockDeviceIdService();
    sut = DeviceEnrollmentGuard(deviceIdService: mockIdService);
  });

  group('DeviceEnrollmentGuard', () {
    test('initial state: isEnrolled=false, hasChecked=false', () {
      expect(sut.isEnrolled, isFalse);
      expect(sut.hasChecked, isFalse);
    });

    test('check() with stored id sets isEnrolled=true, hasChecked=true', () async {
      when(() => mockIdService.load()).thenAnswer((_) async => 'D01');
      await sut.check();
      expect(sut.isEnrolled, isTrue);
      expect(sut.hasChecked, isTrue);
    });

    test('check() with null id sets isEnrolled=false, hasChecked=true', () async {
      when(() => mockIdService.load()).thenAnswer((_) async => null);
      await sut.check();
      expect(sut.isEnrolled, isFalse);
      expect(sut.hasChecked, isTrue);
    });

    test('markEnrolled() sets isEnrolled=true', () {
      sut.markEnrolled();
      expect(sut.isEnrolled, isTrue);
    });

    test('markEnrolled() notifies listeners', () {
      var notified = false;
      sut
        ..addListener(() => notified = true)
        ..markEnrolled();
      expect(notified, isTrue);
    });

    test('check() notifies listeners', () async {
      when(() => mockIdService.load()).thenAnswer((_) async => null);
      var notified = false;
      sut.addListener(() => notified = true);
      await sut.check();
      expect(notified, isTrue);
    });
  });
}
```

- [ ] **Step 2: Run — expect compile failure**

```bash
cd app && flutter test test/router/device_enrollment_guard_test.dart
```

- [ ] **Step 3: Implement `DeviceEnrollmentGuard`**

```dart
// app/lib/src/router/device_enrollment_guard.dart
import 'package:flutter/foundation.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

/// Guards all routes until this device has been assigned an identity.
///
/// Works with GoRouter's `redirect` + `refreshListenable` so that:
/// 1. On first launch (no stored device ID), all routes redirect to `/device-enrollment`.
/// 2. After hub registration or terminal pairing, [markEnrolled] is called,
///    which notifies GoRouter to re-evaluate and let the user through.
class DeviceEnrollmentGuard extends ChangeNotifier {
  DeviceEnrollmentGuard({required DeviceIdService deviceIdService})
      : _deviceIdService = deviceIdService;

  final DeviceIdService _deviceIdService;

  bool _isEnrolled = false;
  bool _checked = false;

  bool get isEnrolled => _isEnrolled;
  bool get hasChecked => _checked;

  Future<void> check() async {
    final id = await _deviceIdService.load();
    _isEnrolled = id != null;
    _checked = true;
    notifyListeners();
  }

  void markEnrolled() {
    _isEnrolled = true;
    notifyListeners();
  }
}
```

- [ ] **Step 4: Run — expect green**

```bash
cd app && flutter test test/router/device_enrollment_guard_test.dart
```

Expected: 6 tests pass.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/router/device_enrollment_guard.dart app/test/router/device_enrollment_guard_test.dart
git commit -m "feat(router): add DeviceEnrollmentGuard for first-launch device identity check"
```

---

## Task 11: `DeviceEnrollmentPage`

**Files:**

- Create: `app/lib/src/device_enrollment/device_enrollment_page.dart`

- [ ] **Step 1: Implement `DeviceEnrollmentPage`**

```dart
// app/lib/src/device_enrollment/device_enrollment_page.dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/register_hub_use_case.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';

class DeviceEnrollmentPage extends StatefulWidget {
  const DeviceEnrollmentPage({super.key});

  @override
  State<DeviceEnrollmentPage> createState() => _DeviceEnrollmentPageState();
}

class _DeviceEnrollmentPageState extends State<DeviceEnrollmentPage> {
  bool _isLoading = false;

  Future<void> _enrollAsHub() async {
    setState(() => _isLoading = true);

    final result = await sl<RegisterHubUseCase>()(
      RegisterHubParams(
        platform: _currentPlatform(),
        appVersion: '1.0.0',
      ),
    );

    if (!mounted) return;

    await result.fold(
      (failure) async {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message.toString())),
        );
      },
      (deviceId) async {
        await sl<SyncEngineInitializer>().initialize(deviceId);
        if (!mounted) return;
        sl<DeviceEnrollmentGuard>().markEnrolled();
        // Router re-evaluates and sends to /settings/business (OnboardingGuard check).
      },
    );
  }

  String _currentPlatform() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    return 'unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.enrollmentTitle,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _RoleCard(
                icon: Icons.computer,
                title: context.l10n.enrollmentHubTitle,
                subtitle: context.l10n.enrollmentHubSubtitle,
                isLoading: _isLoading,
                onTap: _enrollAsHub,
              ),
              const SizedBox(height: 16),
              _RoleCard(
                icon: Icons.tablet_android,
                title: context.l10n.enrollmentTerminalTitle,
                subtitle: context.l10n.enrollmentTerminalSubtitle,
                isLoading: false,
                onTap: _isLoading
                    ? null
                    : () => context.push('/device-enrollment/pairing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isLoading,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Icon(icon, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(subtitle),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run analysis**

```bash
cd app && flutter analyze lib/src/device_enrollment/device_enrollment_page.dart
```

Expected: no errors.

- [ ] **Step 3: Commit**

```bash
git add app/lib/src/device_enrollment/device_enrollment_page.dart
git commit -m "feat(enrollment): add DeviceEnrollmentPage with hub/terminal role choice"
```

---

## Task 12: `InitialSyncPage`

**Files:**

- Create: `app/lib/src/device_enrollment/initial_sync_page.dart`

- [ ] **Step 1: Implement `InitialSyncPage`**

```dart
// app/lib/src/device_enrollment/initial_sync_page.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';

class InitialSyncPage extends StatefulWidget {
  const InitialSyncPage({super.key});

  @override
  State<InitialSyncPage> createState() => _InitialSyncPageState();
}

class _InitialSyncPageState extends State<InitialSyncPage> {
  static const _pollInterval = Duration(seconds: 2);
  static const _timeout = Duration(seconds: 90);

  Timer? _pollTimer;
  Timer? _timeoutTimer;
  bool _isTimedOut = false;

  @override
  void initState() {
    super.initState();
    _startSync();
  }

  void _startSync() {
    setState(() => _isTimedOut = false);

    // Trigger an immediate pull instead of waiting for the 15-second scheduler.
    sl<SyncEngine>().syncNow();

    _pollTimer = Timer.periodic(_pollInterval, (_) => _checkConfig());

    _timeoutTimer = Timer(_timeout, () {
      _pollTimer?.cancel();
      if (mounted) setState(() => _isTimedOut = true);
    });
  }

  Future<void> _checkConfig() async {
    final result = await sl<BusinessConfigRepository>().getConfig();
    result.fold(
      (_) {},
      (config) {
        if (config != null && mounted) {
          _pollTimer?.cancel();
          _timeoutTimer?.cancel();
          sl<OnboardingGuard>().markConfigured();
          sl<DeviceEnrollmentGuard>().markEnrolled();
          // Both guards are now satisfied — router sends to '/'.
        }
      },
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isTimedOut) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.wifi_off,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.initialSyncTimeout,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _startSync,
                  child: Text(context.l10n.initialSyncRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            Text(
              context.l10n.initialSyncTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.initialSyncMessage,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run analysis**

```bash
cd app && flutter analyze lib/src/device_enrollment/initial_sync_page.dart
```

Expected: no errors.

- [ ] **Step 3: Commit**

```bash
git add app/lib/src/device_enrollment/initial_sync_page.dart
git commit -m "feat(enrollment): add InitialSyncPage that polls for BusinessConfig after terminal pairing"
```

---

## Task 13: Router updates

**Files:**

- Modify: `app/lib/src/router/app_router.dart`

- [ ] **Step 1: Update `AppRouter.init()` to accept both guards**

Replace the current signature of `AppRouter.init()`:

```dart
// BEFORE
static void init(OnboardingGuard guard, {required EnvironmentConfig config}) {
```

With:

```dart
// AFTER
static void init(
  OnboardingGuard guard,
  DeviceEnrollmentGuard deviceEnrollmentGuard, {
  required EnvironmentConfig config,
}) {
```

Add the necessary import at the top of `app_router.dart`:

```dart
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/device_enrollment/device_enrollment_page.dart';
import 'package:mollar_tpv/src/device_enrollment/initial_sync_page.dart';
```

- [ ] **Step 2: Replace `refreshListenable` and the redirect**

Replace:

```dart
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: guard,
      observers: [LoggingNavigatorObserver()],
      redirect: (context, state) {
        final location = state.matchedLocation;
        final onSettings = location.startsWith(SettingsRoutes.basePath);
        final onDevSeed = location == '/dev-seed';

        if (!guard.isConfigured && !onSettings && !onDevSeed) {
          if (config.environment == AppEnvironment.dev) {
            return '/dev-seed';
          }
          return '${SettingsRoutes.basePath}/${SettingsRoutes.businessPath}';
        }
        return null;
      },
```

With:

```dart
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: Listenable.merge([deviceEnrollmentGuard, guard]),
      observers: [LoggingNavigatorObserver()],
      redirect: (context, state) {
        final location = state.matchedLocation;
        final onEnrollment = location.startsWith('/device-enrollment');
        final onSettings = location.startsWith(SettingsRoutes.basePath);
        final onDevSeed = location == '/dev-seed';

        // Step 1: device must choose a role before anything else.
        if (!deviceEnrollmentGuard.isEnrolled && !onEnrollment && !onDevSeed) {
          return '/device-enrollment';
        }

        // Step 2: business config must be saved (existing onboarding logic).
        if (!guard.isConfigured && !onSettings && !onDevSeed && !onEnrollment) {
          if (config.environment == AppEnvironment.dev) {
            return '/dev-seed';
          }
          return '${SettingsRoutes.basePath}/${SettingsRoutes.businessPath}';
        }

        return null;
      },
```

Add the needed import for `Listenable`:

```dart
import 'package:flutter/foundation.dart';
```

- [ ] **Step 3: Add the three new routes before the settings routes**

In the `routes: [` list, add before `// --- Feature: Settings ---`:

```dart
        // --- Device Enrollment (first-launch only) ---
        GoRoute(
          path: '/device-enrollment',
          name: 'deviceEnrollment',
          pageBuilder: (context, state) => _noTransition(
            state,
            const DeviceEnrollmentPage(),
          ),
          routes: [
            GoRoute(
              path: 'pairing',
              name: 'deviceEnrollmentPairing',
              pageBuilder: (context, state) => _noTransition(
                state,
                PairingPage(
                  onPaired: (deviceInfo) async {
                    final result = await sl<EnrollAsTerminalUseCase>()(deviceInfo);
                    await result.fold(
                      (failure) async => AppLogger.instance.warning(
                        'Terminal enrolment failed: $failure',
                        tag: 'AppRouter',
                      ),
                      (deviceId) async {
                        await sl<SyncEngineInitializer>().initialize(deviceId);
                        AppRouter.router.go('/device-enrollment/syncing');
                      },
                    );
                  },
                ),
              ),
            ),
            GoRoute(
              path: 'syncing',
              name: 'deviceEnrollmentSyncing',
              pageBuilder: (context, state) => _noTransition(
                state,
                const InitialSyncPage(),
              ),
            ),
          ],
        ),
```

Also add the missing imports to `app_router.dart`:

```dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';
```

- [ ] **Step 4: Remove the old `onPaired` callback in the Settings route**

In the existing `SettingsRoutes.routes(...)` call, replace:

```dart
          onPaired: (deviceInfo) async {
            final idService = GetIt.instance<DeviceIdService>();
            await idService.save(deviceInfo.deviceId);
          },
```

With:

```dart
          onPaired: (_) {
            // Pairing from Settings (device already enrolled) — no-op.
            // First-launch pairing is handled by /device-enrollment/pairing.
          },
```

- [ ] **Step 5: Run analysis**

```bash
cd app && flutter analyze lib/src/router/app_router.dart
```

Expected: no errors.

- [ ] **Step 6: Commit**

```bash
git add app/lib/src/router/app_router.dart
git commit -m "feat(router): add DeviceEnrollmentGuard redirect and enrollment route tree"
```

---

## Task 14: `AppScaffold` simplification

**Files:**

- Modify: `app/lib/src/scaffold/app_scaffold.dart`

- [ ] **Step 1: Replace `_initSyncEngine()` body**

In `app/lib/src/scaffold/app_scaffold.dart`, replace the entire `_initSyncEngine()` method:

```dart
// REMOVE this entire method body:
  Future<void> _initSyncEngine() async {
    final idService = sl<DeviceIdService>();
    var deviceId = await idService.load();

    if (deviceId == null) {
      // First launch — become hub D01.
      deviceId = 'D01';
      await idService.save(deviceId);

      // Register self as owner device.
      final deviceRepository = sl<DeviceRepository>();
      await deviceRepository.registerDevice(
        deviceId: deviceId,
        deviceName: 'Principal',
        role: DeviceRole.owner,
        platform: _currentPlatform(),
        appVersion: '1.0.0',
      );
    }

    // Build SyncEngine with the real deviceId and register it.
    final engine = _buildSyncEngine(deviceId: deviceId);
    sl.registerSingleton<SyncEngine>(engine);

    await engine.start();
    AppLogger.instance.info(
      'SyncEngine started as device $deviceId',
      tag: 'AppScaffold',
    );
  }
```

Replace with:

```dart
  Future<void> _initSyncEngine() async {
    final deviceId = await sl<DeviceIdService>().load();
    // DeviceEnrollmentGuard blocks routing until a deviceId is stored,
    // so null here means the app is rendering before the guard redirected —
    // safe to skip; the guard will route to /device-enrollment.
    if (deviceId == null) return;
    await sl<SyncEngineInitializer>().initialize(DeviceId.fromTrusted(deviceId));
  }
```

- [ ] **Step 2: Remove the `_buildSyncEngine()` method and `_currentPlatform()` method**

Delete the entire `_buildSyncEngine()` method (it is now in `SyncEngineInitializer`) and the `_currentPlatform()` method (it is now in `DeviceEnrollmentPage`).

- [ ] **Step 3: Remove unused imports**

Remove any imports from `app_scaffold.dart` that are now unused after deleting those methods. Specifically, check for and remove:
- `import 'package:mollar_device_domain/mollar_device_domain.dart';` if only used by the deleted code.
- `import 'dart:io';` if only used by `_currentPlatform()`.

Then add the import for `SyncEngineInitializer`:

```dart
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';
```

- [ ] **Step 4: Run analysis**

```bash
cd app && flutter analyze lib/src/scaffold/app_scaffold.dart
```

Expected: no errors.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/scaffold/app_scaffold.dart
git commit -m "refactor(scaffold): simplify _initSyncEngine — remove D01 auto-assign, delegate to SyncEngineInitializer"
```

---

## Task 15: DI and bootstrap updates

**Files:**

- Modify: `app/lib/src/di/injection.dart`
- Modify: `app/lib/src/bootstrap.dart`

- [ ] **Step 1: Register new singletons in `injection.dart`**

In `app/lib/src/di/injection.dart`, add the following imports:

```dart
import 'package:mollar_tpv/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/register_hub_use_case.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';
```

In the section `// --- App: Onboarding Guard, Startup Chain Verifier ---`, extend the `sl` cascade to add:

```dart
    ..registerLazySingleton<SyncEngineInitializer>(
      () => SyncEngineInitializer(
        adapter: sl<AppTableSyncAdapter>(),
        deviceRegistry: sl<DeviceRegistry>(),
        deviceRepository: sl<DeviceRepository>(),
        sl: sl,
      ),
    )
    ..registerLazySingleton<RegisterHubUseCase>(
      () => RegisterHubUseCase(
        deviceRepository: sl<DeviceRepository>(),
        deviceIdService: sl<DeviceIdService>(),
        eventBus: sl<EventBus>(),
      ),
    )
    ..registerLazySingleton<EnrollAsTerminalUseCase>(
      () => EnrollAsTerminalUseCase(
        deviceIdService: sl<DeviceIdService>(),
        eventBus: sl<EventBus>(),
      ),
    )
    ..registerSingleton<DeviceEnrollmentGuard>(
      DeviceEnrollmentGuard(deviceIdService: sl<DeviceIdService>()),
    );
```

- [ ] **Step 2: Update `bootstrap.dart` to check both guards**

In `app/lib/src/bootstrap.dart`, add the import:

```dart
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
```

Replace the guard section:

```dart
// BEFORE
  final guard = sl<OnboardingGuard>();
  await guard.check();
  AppRouter.init(guard, config: sl<EnvironmentConfig>());
```

With:

```dart
// AFTER
  final deviceEnrollmentGuard = sl<DeviceEnrollmentGuard>();
  final onboardingGuard = sl<OnboardingGuard>();
  await Future.wait([
    deviceEnrollmentGuard.check(),
    onboardingGuard.check(),
  ]);
  AppRouter.init(
    onboardingGuard,
    deviceEnrollmentGuard,
    config: sl<EnvironmentConfig>(),
  );
```

- [ ] **Step 3: Run analysis on both files**

```bash
cd app && flutter analyze lib/src/di/injection.dart lib/src/bootstrap.dart
```

Expected: no errors.

- [ ] **Step 4: Run all app tests**

```bash
cd app && flutter test
```

Expected: all tests pass.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/di/injection.dart app/lib/src/bootstrap.dart
git commit -m "feat(di): register DeviceEnrollmentGuard, RegisterHubUseCase, EnrollAsTerminalUseCase, SyncEngineInitializer"
```

---

## Task 16: `DDD_RULES.md` Device context glossary

**Files:**

- Modify: `DDD_RULES.md`

- [ ] **Step 1: Add the Device Context section to the glossary**

In `DDD_RULES.md`, after the Settings Context table (section 1), add:

```markdown
### Device Context (mollar_device_domain)
| Domain Term | Code Name | Definition |
|---|---|---|
| Dispositivo | `Device` | Physical device registered in the TPV network |
| Identificador de dispositivo | `DeviceId` | Non-empty device identifier (D01, D02…) — ✅ exists |
| Nombre del dispositivo | `DeviceName` | Human-readable display name — ✅ exists |
| Rol del dispositivo | `DeviceRole` | Permissions tier: `owner`, `manager`, `terminal` — ✅ exists |
| Código de emparejamiento | `PairingCode` | 6-digit numeric one-time code for terminal registration — ✅ added |
| TPV Principal | `DeviceRole.owner` | The device running the sync server and acting as hub |
| Terminal | `DeviceRole.terminal` | A checkout-only device syncing from the hub |
| Enrolamiento | enrollment | The first-launch process of giving a device its identity in the network |
```

Also add the two new events to the **Events Per Bounded Context** table in section 6:

```markdown
| Device | `HubRegistered`, `TerminalPaired` |
```

- [ ] **Step 2: Run analysis to ensure no Dart files were accidentally touched**

```bash
melos run analyze
```

Expected: no errors.

- [ ] **Step 3: Commit**

```bash
git add DDD_RULES.md
git commit -m "docs(ddd): add Device context to ubiquitous language glossary and event register"
```

---

## Final verification

- [ ] **Run full test suite**

```bash
melos run test
```

Expected: all tests pass across all packages.

- [ ] **Run full analysis**

```bash
melos run analyze
```

Expected: no errors.

- [ ] **Manual smoke test**

1. Run on macOS: `flutter run -d macos`
2. First launch → should see `DeviceEnrollmentPage` (two cards)
3. Tap "Este es el TPV principal" → hub registers, `OnboardingGuard` redirects to business config → complete setup → POS screen
4. Clear app data (delete `SharedPreferences` key `mollar_device_id` by reinstalling or using `DeviceIdService.clear()` in dev console)
5. Tap "Conectar a un TPV existente" → `PairingPage` opens → hub not found (expected in single-device test) → shows wifi_off icon
6. On second device / Android: first launch shows choice; tap "Conectar" → discovers macOS hub → enter pairing code from Dispositivos screen → `InitialSyncPage` spins → config arrives → lands on POS
