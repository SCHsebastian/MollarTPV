# Spec A: Build Hardening — Obfuscation, Secrets & CI

**Covers:** OBFUSCATION_PLAN.md Phases 1 + 2 + 7

**Goal:** Ensure release builds are obfuscated, secrets are externalized, and a repeatable build pipeline exists via melos scripts and GitHub Actions.

**Platforms:** Android, iOS, macOS, Windows, Linux

---

## 1. Flutter Obfuscation + Symbol Storage

### What

All release builds must pass `--obfuscate --split-debug-info=build/symbols/` to the Flutter build command. This strips Dart symbol names from the compiled binary and writes a symbol map to `build/symbols/` for crash report decoding.

### Where

Obfuscation flags are passed exclusively through melos scripts (Section 5). No per-platform build file changes are needed for this — Flutter's CLI handles it cross-platform.

### Symbol Storage

- `build/symbols/` is already gitignored via existing `build/` rules.
- Symbols are archived as CI artifacts per version tag (Section 6).
- Local builds: developers are responsible for keeping symbols if they need to decode crashes from local release builds.

---

## 2. Android R8 Hardening + Build Types

### What

Define 3 Android build types — `debug`, `pre`, and `release` — with increasing hardening. Enable R8 and resource shrinking only for `pre` and `release`.

### Build Variant Matrix

| Build Type | R8 (minify) | Shrink Resources | Obfuscation | Env File | Signing | Use Case |
|------------|-------------|------------------|-------------|----------|---------|----------|
| `debug` | No | No | No | none (defaults) | debug | Daily development, hot reload |
| `pre` | Yes | Yes | Yes | `.env.pre` | debug | Pre-release testing, QA |
| `release` | Yes | Yes | Yes | `.env.pro` | production (Spec C) | Store distribution |

### File: `app/android/app/build.gradle.kts`

```kotlin
buildTypes {
    debug {
        // No hardening — fast builds for development
        signingConfig = signingConfigs.getByName("debug")
    }
    create("pre") {
        isMinifyEnabled = true
        isShrinkResources = true
        proguardFiles(
            getDefaultProguardFile("proguard-android-optimize.txt"),
            "proguard-rules.pro",
        )
        // Pre-release uses debug signing for now
        signingConfig = signingConfigs.getByName("debug")
    }
    release {
        isMinifyEnabled = true
        isShrinkResources = true
        proguardFiles(
            getDefaultProguardFile("proguard-android-optimize.txt"),
            "proguard-rules.pro",
        )
        // Production keystore configured in Spec C
        signingConfig = signingConfigs.getByName("debug")
    }
}
```

### File: `app/android/app/proguard-rules.pro` (new)

R8 can break reflection-based libraries. Keep rules for:

- **Drift/SQLite**: Drift uses code generation (not reflection), so it's safe. But `sqlite3_flutter_libs` loads native `.so` files — keep the JNI bridge.
- **Flutter engine**: Already handled by `proguard-android-optimize.txt`.
- **fpdart / Equatable**: Pure Dart, no reflection. Safe.
- **Dio**: Uses reflection for interceptors — keep Dio classes.

```proguard
# sqlite3_flutter_libs — JNI bridge
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }

# Dio HTTP client
-keep class io.flutter.plugins.** { *; }

# Keep Flutter embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }

# Keep annotations
-keepattributes *Annotation*
```

### Verification

After enabling R8, the Android release build must be smoke-tested:
1. Build: `flutter build apk --release`
2. Install on emulator/device
3. Walk through: onboarding → seed data → POS → checkout → invoice history
4. Verify no `ClassNotFoundException` or missing method errors in logcat

---

## 3. Secrets via `--dart-define-from-file`

### What

Externalize environment-specific values (AEAT URLs, feature flags) from hardcoded Dart into `.env` files read at build time via `--dart-define-from-file`.

### Current State

`libraries/mollar_network/lib/src/environment_config.dart` hardcodes all URLs:

```dart
static const EnvironmentConfig dev = EnvironmentConfig(
  aeatQrValidationUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
  invoiceSubmissionUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroLR',
  enableLogging: true,
);
```

### New `.env` Files

Create 4 env files at the project root (not inside `app/`):

**`.env.dev`:**
```
AEAT_QR_VALIDATION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
AEAT_INVOICE_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroLR
ENABLE_LOGGING=true
```

**`.env.stage`:** Same as dev (staging uses sandbox).

**`.env.pre`:** Same as dev (pre-production uses sandbox).

**`.env.pro`:**
```
AEAT_QR_VALIDATION_URL=https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR
AEAT_INVOICE_SUBMISSION_URL=https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/SuministroLR
ENABLE_LOGGING=false
```

**`.env.example`** (committed to git as a template):
```
# Copy this file to .env.dev / .env.stage / .env.pre / .env.pro
AEAT_QR_VALIDATION_URL=
AEAT_INVOICE_SUBMISSION_URL=
ENABLE_LOGGING=true
```

### Modified `environment_config.dart`

Replace hardcoded values with `String.fromEnvironment()`, keeping current values as defaults so nothing breaks if env file is missing:

```dart
static const EnvironmentConfig dev = EnvironmentConfig(
  aeatQrValidationUrl: String.fromEnvironment(
    'AEAT_QR_VALIDATION_URL',
    defaultValue: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
  ),
  invoiceSubmissionUrl: String.fromEnvironment(
    'AEAT_INVOICE_SUBMISSION_URL',
    defaultValue: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroLR',
  ),
  enableLogging: bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  ),
);
```

The `pro` config uses the same pattern but with production URLs as defaults.

### Entry Points

No changes to `main_*.dart` files. The env file is passed via the build command (melos scripts), not the entry point. Each entry point still calls `bootstrap(AppEnvironment.xxx)` which selects the right `EnvironmentConfig`.

The key insight: `--dart-define-from-file` injects values at compile time. `String.fromEnvironment()` reads them. The `defaultValue` ensures the app works without an env file (backwards compatible).

---

## 4. Gitignore Hardening

### File: `.gitignore`

Add these patterns (some may already be partially covered):

```gitignore
# Secrets & environment
.env*
!.env.example

# Android keystore
*.keystore
*.jks
key.properties

# Symbols (explicit)
build/symbols/
```

---

## 5. Melos Build Scripts

### File: `melos.yaml`

Add a `scripts` section with build commands for 3 variants across all platforms.

### Build Variant Convention

| Variant | Obfuscation | Env File | Entry Point | Use Case |
| ------- | ----------- | -------- | ----------- | -------- |
| `dev` | No | none (defaults) | `main_dev.dart` | Daily development, seed data |
| `pre` | Yes | `.env.pre` | `main_pre.dart` | QA testing, pre-release |
| `release` | Yes | `.env.pro` | `main_pro.dart` | Store distribution |

- **Dev builds** have no obfuscation, no env file, and no special flags — just `flutter run` as you do today. No melos script needed.
- **Pre builds** enable obfuscation + R8 so QA tests what users will get, but use sandbox AEAT endpoints.
- **Release builds** are production-ready with obfuscation + production endpoints.

```yaml
scripts:
  # ── Android ────────────────────────────────────────────────
  build_pre_android:
    description: Build Android pre-release APK (obfuscated, sandbox)
    run: >
      cd app && flutter build apk
      --release
      --obfuscate
      --split-debug-info=build/symbols/android
      --dart-define-from-file=../.env.pre
      -t lib/main_pre.dart

  build_release_android:
    description: Build Android release APK (obfuscated, production)
    run: >
      cd app && flutter build apk
      --release
      --obfuscate
      --split-debug-info=build/symbols/android
      --dart-define-from-file=../.env.pro
      -t lib/main_pro.dart

  build_release_android_bundle:
    description: Build Android release AAB for Play Store
    run: >
      cd app && flutter build appbundle
      --release
      --obfuscate
      --split-debug-info=build/symbols/android
      --dart-define-from-file=../.env.pro
      -t lib/main_pro.dart

  # ── iOS ────────────────────────────────────────────────────
  build_pre_ios:
    description: Build iOS pre-release (obfuscated, sandbox)
    run: >
      cd app && flutter build ios
      --release
      --obfuscate
      --split-debug-info=build/symbols/ios
      --dart-define-from-file=../.env.pre
      -t lib/main_pre.dart

  build_release_ios:
    description: Build iOS release (obfuscated, production)
    run: >
      cd app && flutter build ios
      --release
      --obfuscate
      --split-debug-info=build/symbols/ios
      --dart-define-from-file=../.env.pro
      -t lib/main_pro.dart

  # ── macOS ──────────────────────────────────────────────────
  build_pre_macos:
    description: Build macOS pre-release (obfuscated, sandbox)
    run: >
      cd app && flutter build macos
      --release
      --obfuscate
      --split-debug-info=build/symbols/macos
      --dart-define-from-file=../.env.pre
      -t lib/main_pre.dart

  build_release_macos:
    description: Build macOS release (obfuscated, production)
    run: >
      cd app && flutter build macos
      --release
      --obfuscate
      --split-debug-info=build/symbols/macos
      --dart-define-from-file=../.env.pro
      -t lib/main_pro.dart

  # ── Windows ────────────────────────────────────────────────
  build_pre_windows:
    description: Build Windows pre-release (obfuscated, sandbox)
    run: >
      cd app && flutter build windows
      --release
      --obfuscate
      --split-debug-info=build/symbols/windows
      --dart-define-from-file=../.env.pre
      -t lib/main_pre.dart

  build_release_windows:
    description: Build Windows release (obfuscated, production)
    run: >
      cd app && flutter build windows
      --release
      --obfuscate
      --split-debug-info=build/symbols/windows
      --dart-define-from-file=../.env.pro
      -t lib/main_pro.dart

  # ── Linux ──────────────────────────────────────────────────
  build_pre_linux:
    description: Build Linux pre-release (obfuscated, sandbox)
    run: >
      cd app && flutter build linux
      --release
      --obfuscate
      --split-debug-info=build/symbols/linux
      --dart-define-from-file=../.env.pre
      -t lib/main_pre.dart

  build_release_linux:
    description: Build Linux release (obfuscated, production)
    run: >
      cd app && flutter build linux
      --release
      --obfuscate
      --split-debug-info=build/symbols/linux
      --dart-define-from-file=../.env.pro
      -t lib/main_pro.dart

  # ── Smoke test ─────────────────────────────────────────────
  smoke_test_release:
    description: Build macOS pre-release and verify it launches
    run: >
      cd app && flutter build macos
      --release
      --obfuscate
      --split-debug-info=build/symbols/macos
      --dart-define-from-file=../.env.pre
      -t lib/main_pre.dart
```

---

## 6. CI/CD — GitHub Actions

### Two Workflows

**`.github/workflows/pre-release.yml`** — triggered on `pre/*` tags (e.g. `pre/0.1.0`):

- Builds **pre** variant (sandbox endpoints, obfuscated) for Android + macOS
- Intended for QA testing

**`.github/workflows/release.yml`** — triggered on `v*` tags (e.g. `v0.1.0`):

- Builds **release** variant (production endpoints, obfuscated) for Android + macOS
- Intended for store distribution

### Shared Job Structure (both workflows)

1. **build-android:**
   - Runs on `ubuntu-latest`
   - Sets up Flutter, Java 17
   - Runs `melos bootstrap && melos run generate`
   - Runs `melos run build_pre_android` or `melos run build_release_android_bundle`
   - Uploads `build/symbols/android/` as artifact
   - Uploads APK or AAB as artifact

2. **build-macos:**
   - Runs on `macos-latest`
   - Sets up Flutter
   - Runs `melos bootstrap && melos run generate`
   - Runs `melos run build_pre_macos` or `melos run build_release_macos`
   - Uploads `build/symbols/macos/` as artifact
   - Uploads `.app` as artifact

**Artifact retention:** 90 days (GitHub Actions default). Symbols are tied to the git tag for traceability.

**Future expansion (Spec C):** Add signing steps, iOS/Windows/Linux builds, and automatic GitHub Release creation.

---

## Out of Scope (Spec B and C)

- Database encryption (`sqlcipher_flutter_libs`) — Spec B
- `flutter_secure_storage` — Spec B
- Certificate pinning — Spec B
- Developer account creation (Apple, Google, Microsoft) — Spec C
- Production signing configuration — Spec C
- Play Integrity / App Attest — Spec C
- Code signing certificates — Spec C

---

## Testing Strategy

1. **Android release build smoke test:** Build APK, install on emulator, walk through onboarding → POS → checkout → invoice. Check logcat for R8-related crashes.
2. **macOS release build smoke test:** Build via melos script, launch, verify core flows work with obfuscation enabled.
3. **Environment config test:** Build with `.env.dev`, verify URLs resolve. Build without env file, verify defaults work.
4. **CI verification:** Push a test tag, verify GitHub Actions workflow completes and uploads artifacts.

---

## Files Changed (Summary)

| Action | File |
| ------ | ---- |
| Modify | `app/android/app/build.gradle.kts` |
| Create | `app/android/app/proguard-rules.pro` |
| Modify | `libraries/mollar_network/lib/src/environment_config.dart` |
| Create | `.env.dev`, `.env.stage`, `.env.pre`, `.env.pro` |
| Create | `.env.example` |
| Modify | `.gitignore` |
| Modify | `melos.yaml` |
| Create | `.github/workflows/pre-release.yml` |
| Create | `.github/workflows/release.yml` |
