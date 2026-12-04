# Changelog

All notable changes to Kaspium Wallet are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versions follow [Semantic Versioning](https://semver.org/).

## [1.3.2] - 2026-12-04

Released so the signed APK on GitHub actually contains the fixes below; the
v1.3.1 artifacts predate them.

### Added

- Security workflow: gitleaks secret scanning over the full git history plus
  OSV-Scanner over `pubspec.lock` (CodeQL and dependency-review cannot read the
  pub ecosystem, so neither is used).
- `CODEOWNERS` routing review requests for crypto, storage, auth and CI paths.
- Tests for `TxBuilder` (fee, change, dust, input cap, explicit selection,
  compound), `PinLockout`, Gemini API-key handling, uint64 amount encoding, and
  real widget tests for `AddressOneLineText` replacing the empty placeholder.

### Security

- Repository security features enabled: Dependabot alerts and security updates,
  secret scanning push protection, non-provider pattern scanning.

### Fixed

- PIN lockout now stores its deadline as ISO-8601 UTC. The old format was
  locale dependent, so after switching the app language the deadline could not
  be parsed and the countdown disappeared while the wallet stayed locked.
- `LockScreen` compared the UTC deadline against a local `DateTime.now()`, so
  outside UTC the cooldown never expired. It now compares in UTC and resets the
  attempt budget once a cooldown has elapsed.
- Kaspa output amounts are serialised with an explicit uint64 little-endian
  encoder that rejects values outside the uint64 range instead of silently
  truncating through `Int64`.
- Kaspa Assistant reports "masukkan API key" when no key is configured, rather
  than a generic network failure.
- README logo pointed at a file that does not exist.
- `json_client` request-gap test asserted on first-to-last span, which flaked
  under load; it now asserts each consecutive gap.

## [1.3.1] - 2026-12-04

### Added

- Enterprise DevOps baseline: CI pipeline (analyze, test, debug build, format
  check), tag-driven release workflow with signed APK/AAB, Dependabot for pub
  and GitHub Actions, pull request template.
- Documentation: `docs/architecture.md`, `docs/threat-model.md`,
  `docs/release.md`, plus `SECURITY.md`, `CONTRIBUTING.md` and
  `CODE_OF_CONDUCT.md`.
- Helper scripts: `scripts/build_debug.sh`, `scripts/build_release.sh`,
  `scripts/codegen.sh`.
- `.env.example` and `.gitattributes` for reproducible local setup.

### Changed

- Tightened `analysis_options.yaml`: generated and test sources excluded, and
  bug-catching plus security-relevant lints enabled (`use_build_context_synchronously`,
  `unawaited_futures`, `avoid_print`, `avoid_dynamic_calls` and others).
- CI and release workflows pin Flutter 3.50.1 to match the `>=3.44.0` SDK
  constraint in `pubspec.yaml`.
- README rewritten with badges, quick start, build steps, CI/CD and security
  overview.

### Fixed

- Release signing: the keystore is decoded into `android/app/` and
  `storeFile=upload-keystore.jks` now resolves correctly (the previous
  `../upload-keystore.jks` pointed at a non-existent `android/upload-keystore.jks`).
  The workflow also fails fast when signing secrets are missing.
- Gradle wrapper is tracked again so CI can build without a preinstalled Gradle.
- Removed a hardcoded Gemini API key from `lib/ai/gemini_service.dart`; the key
  now comes from user settings only.
- Updated the previously failing `AddressTxSyncer` pause/resume test.

### Security

- Repository scanning: no `key.properties`, `*.jks`, `google-services.json` or
  `.env` files are tracked, and they are now explicitly ignored.
- LICENSE retains the original copyright holders and adds
  PT. KARYA LANGIT DIGITAL.

## [1.3.0]

- Previous public release. See the git history and GitHub releases for details.

## 0.3.0 - Kaspa Wallet Beta

* Second beta release.

## 0.2.0 - Kaspa Wallet Beta

* First beta release.

## 0.1.0 - Kaspa Wallet Preview

* Preview version.