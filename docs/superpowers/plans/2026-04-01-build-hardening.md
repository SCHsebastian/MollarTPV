# Build Hardening Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Configure obfuscation, R8, secrets externalization, melos build scripts, and CI/CD for all platforms with dev/pre/release variants.

**Architecture:** Build-tooling and config changes only — no Dart application code changes except `environment_config.dart` (to read from `String.fromEnvironment`). Melos scripts wrap Flutter build commands with the right flags per variant. GitHub Actions workflows build on tag push.

**Tech Stack:** Flutter CLI, Melos, Gradle (Kotlin DSL), GitHub Actions, `--dart-define-from-file`

---

### Task 1: Gitignore hardening

**Files:**
- Modify: `.gitignore`

- [ ] **Step 1: Add secret and keystore patterns to .gitignore**

Append to the end of `.gitignore`:

```gitignore
# Secrets & environment files
.env*
!.env.example

# Android keystore
*.keystore
*.jks
key.properties

# Debug symbols (explicit)
build/symbols/
```

- [ ] **Step 2: Verify gitignore works**

Run:
```bash
touch .env.dev && git status
```

Expected: `.env.dev` should NOT appear in untracked files.

- [ ] **Step 3: Clean up test file and commit**

```bash
rm .env.dev
git add .gitignore
git commit -m "chore: harden .gitignore with env files, keystores, and symbols"
```

---

### Task 2: Create environment files

**Files:**
- Create: `.env.dev`
- Create: `.env.stage`
- Create: `.env.pre`
- Create: `.env.pro`
- Create: `.env.example`

- [ ] **Step 1: Create `.env.example` (committed to git)**

```
# Mollar TPV environment configuration
# Copy to .env.dev / .env.stage / .env.pre / .env.pro
AEAT_QR_BASE_URL=
AEAT_SUBMISSION_URL=
ENABLE_LOGGING=true
```

- [ ] **Step 2: Create `.env.dev`**

```
AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
AEAT_SUBMISSION_URL=http://localhost:8080/api/verifactu
ENABLE_LOGGING=true
```

- [ ] **Step 3: Create `.env.stage`**

```
AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SusistemaVNT
ENABLE_LOGGING=true
```

- [ ] **Step 4: Create `.env.pre`**

```
AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT
ENABLE_LOGGING=true
```

- [ ] **Step 5: Create `.env.pro`**

```
AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT
ENABLE_LOGGING=false
```

- [ ] **Step 6: Commit `.env.example` only**

```bash
git add -f .env.example
git commit -m "chore: add .env.example template for environment configuration"
```

Note: The `.env.dev/stage/pre/pro` files are gitignored and stay local.

---

### Task 3: Externalize environment config to `String.fromEnvironment`

**Files:**
- Modify: `libraries/mollar_network/lib/src/environment_config.dart`

- [ ] **Step 1: Replace hardcoded URLs with `String.fromEnvironment`**

Replace the full content of `libraries/mollar_network/lib/src/environment_config.dart` with:

```dart
import 'package:mollar_network/src/environment.dart';

/// Centralized URL configuration per environment.
///
/// Values are injected at compile time via `--dart-define-from-file`.
/// If no env file is provided, hardcoded defaults are used (backwards
/// compatible with `flutter run` during development).
class EnvironmentConfig {
  const EnvironmentConfig._({
    required this.environment,
    required this.aeatQrBaseUrl,
    required this.aeatSubmissionUrl,
    required this.enableLogging,
  });

  /// Creates the config for the given [environment].
  factory EnvironmentConfig.fromEnvironment(AppEnvironment environment) {
    return _configs[environment]!;
  }

  /// Current environment.
  final AppEnvironment environment;

  /// AEAT QR verification base URL.
  final String aeatQrBaseUrl;

  /// AEAT invoice submission endpoint (SOAP/REST — used in SP7+).
  final String aeatSubmissionUrl;

  /// Whether to enable network request logging.
  final bool enableLogging;

  /// Convenience: is this a production build?
  bool get isProduction => environment == AppEnvironment.pro;

  // Compile-time values from --dart-define-from-file.
  // Defaults match the current hardcoded values so `flutter run` works
  // without an env file.
  static const _qrBase = String.fromEnvironment(
    'AEAT_QR_BASE_URL',
    defaultValue: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
  );
  static const _submissionDev = String.fromEnvironment(
    'AEAT_SUBMISSION_URL',
    defaultValue: 'http://localhost:8080/api/verifactu',
  );
  static const _submissionStage = String.fromEnvironment(
    'AEAT_SUBMISSION_URL',
    defaultValue: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/SusistemaVNT',
  );
  static const _submissionPre = String.fromEnvironment(
    'AEAT_SUBMISSION_URL',
    defaultValue: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT',
  );
  static const _submissionPro = String.fromEnvironment(
    'AEAT_SUBMISSION_URL',
    defaultValue: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT',
  );
  static const _logging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );

  static final _configs = {
    AppEnvironment.dev: EnvironmentConfig._(
      environment: AppEnvironment.dev,
      aeatQrBaseUrl: _qrBase,
      aeatSubmissionUrl: _submissionDev,
      enableLogging: _logging,
    ),
    AppEnvironment.stage: EnvironmentConfig._(
      environment: AppEnvironment.stage,
      aeatQrBaseUrl: _qrBase,
      aeatSubmissionUrl: _submissionStage,
      enableLogging: _logging,
    ),
    AppEnvironment.pre: EnvironmentConfig._(
      environment: AppEnvironment.pre,
      aeatQrBaseUrl: _qrBase,
      aeatSubmissionUrl: _submissionPre,
      enableLogging: _logging,
    ),
    AppEnvironment.pro: EnvironmentConfig._(
      environment: AppEnvironment.pro,
      aeatQrBaseUrl: _qrBase,
      aeatSubmissionUrl: _submissionPro,
      enableLogging: _logging,
    ),
  };
}
```

**Key design note:** When `--dart-define-from-file` is provided, `String.fromEnvironment` returns the injected value. When running plain `flutter run` (dev), no env file is passed, so defaults kick in. This means development workflow is unchanged — no env file needed for daily work.

- [ ] **Step 2: Verify the app still runs without an env file**

Run:
```bash
cd app && flutter run -d macos -t lib/main_dev.dart
```

Expected: App launches normally using default URLs.

- [ ] **Step 3: Commit**

```bash
git add libraries/mollar_network/lib/src/environment_config.dart
git commit -m "feat: externalize environment URLs via String.fromEnvironment"
```

---

### Task 4: Android R8 hardening + build types

**Files:**
- Modify: `app/android/app/build.gradle.kts`
- Create: `app/android/app/proguard-rules.pro`

- [ ] **Step 1: Create proguard-rules.pro**

Create `app/android/app/proguard-rules.pro`:

```proguard
# sqlite3_flutter_libs — JNI bridge for Drift
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }

# Flutter engine and plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep annotations (used by various libraries)
-keepattributes *Annotation*
```

- [ ] **Step 2: Update build.gradle.kts with debug/pre/release build types**

Replace the full content of `app/android/app/build.gradle.kts`:

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.mollar_tpv"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.mollar_tpv"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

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
            // Production keystore — configured in Spec C
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
```

- [ ] **Step 3: Verify Android release build compiles**

Run:
```bash
cd app && flutter build apk --release
```

Expected: Build succeeds. APK generated at `build/app/outputs/flutter-apk/app-release.apk`. R8 shrinking messages visible in build output.

- [ ] **Step 4: Commit**

```bash
git add app/android/app/build.gradle.kts app/android/app/proguard-rules.pro
git commit -m "feat(android): enable R8 minification and add pre/release build types"
```

---

### Task 5: Melos build scripts

**Files:**
- Modify: `melos.yaml`

- [ ] **Step 1: Add scripts section to melos.yaml**

Replace the full content of `melos.yaml`:

```yaml
name: mollar_tpv

packages:
  - app
  - core/**
  - features/**
  - libraries/**

scripts:
  # ── Existing dev scripts ───────────────────────────────────
  analyze:
    exec: flutter analyze
  test:
    exec: flutter test
    concurrency: 4
  generate:
    exec: dart run build_runner build --delete-conflicting-outputs
    packageFilters:
      dependsOn: build_runner
  format:
    exec: dart format .
  format_check:
    exec: dart format --set-exit-if-changed .
  l10n:
    run: melos run csv2arb && melos run gen_l10n
  csv2arb:
    exec: dart run tool/csv_to_arb.dart
    packageFilters:
      scope: mollar_l10n
  gen_l10n:
    exec: flutter gen-l10n
    packageFilters:
      scope: mollar_l10n
  clean:
    exec: flutter clean
  prepare:
    run: melos clean && melos bootstrap && melos run l10n && melos run generate && melos run analyze && melos run test

  # ── Pre-release builds (obfuscated, sandbox endpoints) ─────
  build_pre_android:
    description: Android pre-release APK (obfuscated, sandbox)
    run: cd app && flutter build apk --release --obfuscate --split-debug-info=build/symbols/android --dart-define-from-file=../.env.pre -t lib/main_pre.dart

  build_pre_ios:
    description: iOS pre-release (obfuscated, sandbox)
    run: cd app && flutter build ios --release --obfuscate --split-debug-info=build/symbols/ios --dart-define-from-file=../.env.pre -t lib/main_pre.dart

  build_pre_macos:
    description: macOS pre-release (obfuscated, sandbox)
    run: cd app && flutter build macos --release --obfuscate --split-debug-info=build/symbols/macos --dart-define-from-file=../.env.pre -t lib/main_pre.dart

  build_pre_windows:
    description: Windows pre-release (obfuscated, sandbox)
    run: cd app && flutter build windows --release --obfuscate --split-debug-info=build/symbols/windows --dart-define-from-file=../.env.pre -t lib/main_pre.dart

  build_pre_linux:
    description: Linux pre-release (obfuscated, sandbox)
    run: cd app && flutter build linux --release --obfuscate --split-debug-info=build/symbols/linux --dart-define-from-file=../.env.pre -t lib/main_pre.dart

  # ── Release builds (obfuscated, production endpoints) ──────
  build_release_android:
    description: Android release APK (obfuscated, production)
    run: cd app && flutter build apk --release --obfuscate --split-debug-info=build/symbols/android --dart-define-from-file=../.env.pro -t lib/main_pro.dart

  build_release_android_bundle:
    description: Android release AAB for Play Store
    run: cd app && flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/android --dart-define-from-file=../.env.pro -t lib/main_pro.dart

  build_release_ios:
    description: iOS release (obfuscated, production)
    run: cd app && flutter build ios --release --obfuscate --split-debug-info=build/symbols/ios --dart-define-from-file=../.env.pro -t lib/main_pro.dart

  build_release_macos:
    description: macOS release (obfuscated, production)
    run: cd app && flutter build macos --release --obfuscate --split-debug-info=build/symbols/macos --dart-define-from-file=../.env.pro -t lib/main_pro.dart

  build_release_windows:
    description: Windows release (obfuscated, production)
    run: cd app && flutter build windows --release --obfuscate --split-debug-info=build/symbols/windows --dart-define-from-file=../.env.pro -t lib/main_pro.dart

  build_release_linux:
    description: Linux release (obfuscated, production)
    run: cd app && flutter build linux --release --obfuscate --split-debug-info=build/symbols/linux --dart-define-from-file=../.env.pro -t lib/main_pro.dart

  # ── Smoke test ─────────────────────────────────────────────
  smoke_test_release:
    description: Build macOS pre-release to verify obfuscation works
    run: cd app && flutter build macos --release --obfuscate --split-debug-info=build/symbols/macos --dart-define-from-file=../.env.pre -t lib/main_pre.dart
```

- [ ] **Step 2: Verify existing scripts still work**

Run:
```bash
melos run --list
```

Expected: All original scripts (`analyze`, `test`, `generate`, `format`, `l10n`, `clean`, `prepare`) plus all new `build_pre_*`, `build_release_*`, and `smoke_test_release` scripts are listed.

- [ ] **Step 3: Verify a build script works**

Run:
```bash
melos run smoke_test_release
```

Expected: macOS release build succeeds with obfuscation. Symbol files appear in `app/build/symbols/macos/`.

- [ ] **Step 4: Commit**

```bash
git add melos.yaml
git commit -m "feat: add melos build scripts for pre/release variants across all platforms"
```

---

### Task 6: GitHub Actions workflows

**Files:**
- Create: `.github/workflows/pre-release.yml`
- Create: `.github/workflows/release.yml`

- [ ] **Step 1: Create `.github/workflows/` directory**

```bash
mkdir -p .github/workflows
```

- [ ] **Step 2: Create pre-release workflow**

Create `.github/workflows/pre-release.yml`:

```yaml
name: Pre-Release Build

on:
  push:
    tags:
      - 'pre/*'

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.41.2'
          channel: stable

      - name: Install melos
        run: dart pub global activate melos

      - name: Bootstrap
        run: melos bootstrap

      - name: Code generation
        run: melos run generate

      - name: Create env file
        run: |
          cat <<'EOF' > .env.pre
          AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
          AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT
          ENABLE_LOGGING=true
          EOF

      - name: Build Android APK
        run: melos run build_pre_android

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: android-pre-apk
          path: app/build/app/outputs/flutter-apk/app-release.apk
          retention-days: 90

      - name: Upload symbols
        uses: actions/upload-artifact@v4
        with:
          name: android-pre-symbols
          path: app/build/symbols/android/
          retention-days: 90

  build-macos:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.41.2'
          channel: stable

      - name: Install melos
        run: dart pub global activate melos

      - name: Bootstrap
        run: melos bootstrap

      - name: Code generation
        run: melos run generate

      - name: Create env file
        run: |
          cat <<'EOF' > .env.pre
          AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
          AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT
          ENABLE_LOGGING=true
          EOF

      - name: Build macOS
        run: melos run build_pre_macos

      - name: Upload macOS app
        uses: actions/upload-artifact@v4
        with:
          name: macos-pre-app
          path: app/build/macos/Build/Products/Release/
          retention-days: 90

      - name: Upload symbols
        uses: actions/upload-artifact@v4
        with:
          name: macos-pre-symbols
          path: app/build/symbols/macos/
          retention-days: 90
```

- [ ] **Step 3: Create release workflow**

Create `.github/workflows/release.yml`:

```yaml
name: Release Build

on:
  push:
    tags:
      - 'v*'

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.41.2'
          channel: stable

      - name: Install melos
        run: dart pub global activate melos

      - name: Bootstrap
        run: melos bootstrap

      - name: Code generation
        run: melos run generate

      - name: Create env file
        run: |
          cat <<'EOF' > .env.pro
          AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
          AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT
          ENABLE_LOGGING=false
          EOF

      - name: Build Android AAB
        run: melos run build_release_android_bundle

      - name: Upload AAB
        uses: actions/upload-artifact@v4
        with:
          name: android-release-aab
          path: app/build/app/outputs/bundle/release/app-release.aab
          retention-days: 90

      - name: Upload symbols
        uses: actions/upload-artifact@v4
        with:
          name: android-release-symbols
          path: app/build/symbols/android/
          retention-days: 90

  build-macos:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.41.2'
          channel: stable

      - name: Install melos
        run: dart pub global activate melos

      - name: Bootstrap
        run: melos bootstrap

      - name: Code generation
        run: melos run generate

      - name: Create env file
        run: |
          cat <<'EOF' > .env.pro
          AEAT_QR_BASE_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR
          AEAT_SUBMISSION_URL=https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT
          ENABLE_LOGGING=false
          EOF

      - name: Build macOS
        run: melos run build_release_macos

      - name: Upload macOS app
        uses: actions/upload-artifact@v4
        with:
          name: macos-release-app
          path: app/build/macos/Build/Products/Release/
          retention-days: 90

      - name: Upload symbols
        uses: actions/upload-artifact@v4
        with:
          name: macos-release-symbols
          path: app/build/symbols/macos/
          retention-days: 90
```

- [ ] **Step 4: Commit**

```bash
git add .github/
git commit -m "ci: add GitHub Actions workflows for pre-release and release builds"
```

---

### Task 7: Smoke test — full verification

**Files:** None (verification only)

- [ ] **Step 1: Verify dev still works without env file**

Run:
```bash
cd app && flutter run -d macos -t lib/main_dev.dart
```

Expected: App launches with default URLs. No regression.

- [ ] **Step 2: Verify pre build with obfuscation**

Run:
```bash
melos run build_pre_macos
```

Expected: Build succeeds. Symbol files generated at `app/build/symbols/macos/`.

- [ ] **Step 3: Verify melos scripts list**

Run:
```bash
melos run --list
```

Expected: All scripts visible — original dev scripts + new build scripts.

- [ ] **Step 4: Run existing tests**

Run:
```bash
melos run test
```

Expected: All tests pass. Environment config changes don't affect tests (defaults are the same as before).

- [ ] **Step 5: Final commit if any fixes were needed**

```bash
git add .
git commit -m "fix: address issues found during build hardening smoke test"
```
