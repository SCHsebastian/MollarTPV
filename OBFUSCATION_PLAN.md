# Obfuscation & Release Hardening Plan

Ordered by priority and dependency.

## Phase 1 — Minimum viable obfuscation (do this first)

- [ ] **Add `--obfuscate --split-debug-info` to all release builds** — this is the single most impactful step. Every platform, every build.
- [ ] **Store symbols safely** — the `build/symbols/` folders are your crash report decoder. Archive them per version (e.g., upload to cloud storage or your CI artifacts).
- [ ] **Verify R8 is enabled for Android** — check `android/app/build.gradle` has `minifyEnabled true` and `shrinkResources true` in the `release` buildType.
- [ ] **Test release builds** — obfuscation can break reflection-based code. Build and smoke-test each platform in release mode.

## Phase 2 — Secrets management

- [ ] **Audit hardcoded secrets** — search the codebase for API keys, URLs, or tokens in source files.
- [ ] **Move secrets to `--dart-define-from-file`** — create a gitignored `.env` file and read values with `String.fromEnvironment()`.
- [ ] **Secure Android Keystore** — store your upload keystore outside the repo. Reference it via `key.properties` (gitignored).

## Phase 3 — Data protection

- [ ] **Encrypt the local database** — add `sqlcipher_flutter_libs` to encrypt your Drift SQLite DB. Your invoice hash chain is legally sensitive data.
- [ ] **Secure SharedPreferences / local storage** — use `flutter_secure_storage` for any tokens or sensitive config.

## Phase 4 — Network security

- [ ] **Certificate pinning** — add a Dio interceptor to pin your server's certificate. Prevents MITM attacks on Verifactu API calls.
- [ ] **Force HTTPS** — ensure no plain HTTP endpoints exist in any environment config.

## Phase 5 — Platform-specific signing

- [ ] **Android** — App signing via Google Play App Signing (upload key + Google-managed signing key).
- [ ] **iOS / macOS** — Apple Developer certificates + provisioning profiles via Xcode.
- [ ] **Windows** — EV code signing certificate (avoids SmartScreen "unknown publisher" warnings).
- [ ] **Linux** — GPG-sign your `.deb`/`.rpm` packages.

## Phase 6 — Runtime integrity (advanced, pre-Verifactu launch)

- [ ] **Android Play Integrity API** — detect rooted devices or tampered APKs.
- [ ] **iOS App Attest** — Apple's equivalent for runtime integrity verification.
- [ ] **Tamper detection logic** — consider checksumming critical assets (like hash chain logic) at runtime.

## Phase 7 — CI/CD automation

- [ ] **Add a `melos run build_release` script** — wraps obfuscation flags for all platforms.
- [ ] **Automate symbol archival** — CI pipeline stores symbols per version tag.
- [ ] **Add release build smoke tests** — catch obfuscation-related crashes before publishing.

---

**Start with Phase 1 — it takes 10 minutes and covers 80% of the protection.** Phases 2-3 before any beta users. Phases 4-6 before Verifactu compliance deadline. Phase 7 when you're tired of doing it manually.
