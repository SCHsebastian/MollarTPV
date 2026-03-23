# Launch & Build Reference

## Flutter Environment

- **Flutter:** 3.41.2 (stable)
- **Dart SDK:** 3.11.0
- **Flutter binary:** `/Users/sebastiancardona/flutter_learning/flutter/bin/flutter`
- **Note:** Flutter is NOT in the system PATH. Use the full path above for CLI commands, or run via the IDE run button (VS Code / Android Studio).

### Shell alias (optional)

Add to `~/.zshrc` to avoid typing the full path:

```sh
export PATH="$PATH:/Users/sebastiancardona/flutter_learning/flutter/bin"
```

---

## Available Devices

| Device | ID | Platform | Notes |
|---|---|---|---|
| macOS (desktop) | `macos` | darwin-arm64 | | **Default for dev** — fastest hot-reload |
| iPhone de Sebastián | wireless | iOS 26.4 | Physical device (wireless) |

### Android Emulators

| Emulator | ID | Notes |
|---|---|---|
| Pixel 3a API 35 | `Pixel_3a_API_35` | Standard phone |
| Pixel Fold API 35 | `Pixel_Fold_API_35` | Foldable — good for tablet-first testing |
| Medium Phone | `Medium_Phone` | Generic |
| Small Phone | `Small_Phone` | Generic |

---

## Common Commands

All commands assume you're in the project root (`/Users/sebastiancardona/Verifactu/mollar_tpv`).

```sh
FLUTTER="/Users/sebastiancardona/flutter_learning/flutter/bin/flutter"

# 1. Install dependencies
$FLUTTER pub get

# 2. Run code generation (freezed, drift, json_serializable, retrofit)
dart run build_runner build --delete-conflicting-outputs

# 3. Watch mode (auto-regenerate on file changes)
dart run build_runner watch --delete-conflicting-outputs

# 4. Launch on Chrome (default)
$FLUTTER run -d chrome

# 5. Launch on Android emulator
$FLUTTER emulators --launch Pixel_Fold_API_35   # start emulator first
$FLUTTER run -d emulator-5554                    # then run the app

# 6. Launch on macOS desktop
$FLUTTER run -d macos

# 7. Run tests
$FLUTTER test

# 8. Analyze code
$FLUTTER analyze
```

---

## Build Order (from scratch)

1. `flutter pub get` — resolve dependencies
2. `dart run build_runner build --delete-conflicting-outputs` — generate `.freezed.dart`, `.g.dart` files
3. `flutter run -d chrome` — launch the app

> **Important:** Steps 1 and 2 must complete before the project compiles.
> Generated files (`.freezed.dart`, `.g.dart`) are gitignored — always regenerate after a fresh clone.

---

## IDE (VS Code)

The user primarily launches via the **Run button** in the IDE.
VS Code auto-detects Flutter and provides a device selector in the bottom status bar.
No special launch configuration needed — the default `lib/main.dart` entry point works.
