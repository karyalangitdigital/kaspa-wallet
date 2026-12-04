# Contributing to Kaspium Wallet

Thank you for contributing! This document covers setup, workflow, and standards.

## Development Setup

### Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| Flutter SDK | `>=3.44.0 <4.0.0` | Use [FVM](https://fvm.app) to pin: `fvm use 3.50.1` |
| Dart SDK | Bundled with Flutter | |
| Android Studio | Latest stable | For Android emulator, Gradle, signing |
| Java | 17 (JDK) | Required by Gradle 8+ |
| Git | Latest | With LF line endings (`git config --global core.autocrlf input`) |

### First-Time Setup

```bash
# 1. Clone
git clone https://github.com/kaspium/kaspium_wallet.git
cd kaspium_wallet

# 2. Pin Flutter version (if using FVM)
fvm install
fvm use

# 3. Install dependencies
fvm flutter pub get

# 4. Generate code (freezed, json_serializable, etc.)
fvm flutter pub run build_runner build --delete-conflicting-outputs

# 5. Configure local properties (Android SDK path)
# Copy android/local.properties.example to android/local.properties and edit
cp android/local.properties.example android/local.properties

# 6. Run on emulator/device
fvm flutter run
```

### Environment Variables

No `.env` required for development. Release builds need:
- `android/key.properties` (keystore passwords) â€” **never commit**
- `android/app/google-services.json` (Firebase) â€” **never commit**

See `RELEASE.md` for release build setup.

## Code Generation

This project uses `build_runner` for:
- `freezed` / `json_serializable` (data models)
- `riverpod_generator` (providers)

```bash
# One-time generation
fvm flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode during development
fvm flutter pub run build_runner watch --delete-conflicting-outputs
```

## Code Standards

### Static Analysis

```bash
# Must pass with zero issues
fvm flutter analyze
```

- `analysis_options.yaml` uses `flutter_lints` + strict rules
- **No `// ignore:` comments** without justification in PR description
- Deprecated APIs (`package:flutter/material.dart`) are being migrated

### Formatting

```bash
fvm dart format --set-exit-if-changed .
```

CI runs this check.

### Testing

```bash
# Unit + widget tests
fvm flutter test

# Integration tests (requires device/emulator)
fvm flutter test integration_test/
```

- **All tests must pass** before merge
- New features require unit tests; UI changes require widget/golden tests
- Target: >80% coverage on `core/crypto/`, `kaspa/`, `wallet_service/`

### Architecture

```
lib/
â”œâ”€â”€ app/              # Router, theme, bootstrap, DI
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ crypto/       # Keys, mnemonic, signing (AUDITED)
â”‚   â”œâ”€â”€ network/      # RPC/REST clients
â”‚   â”œâ”€â”€ storage/      # Secure storage, local DB
â”‚   â”œâ”€â”€ error/        # Error types, handling
â”‚   â”œâ”€â”€ utils/        # Shared utilities
â”‚   â””â”€â”€ constants/    # App-wide constants
â”œâ”€â”€ features/
â”‚   â”œâ”€â”€ onboarding/   # data/ domain/ presentation/
â”‚   â”œâ”€â”€ wallet/
â”‚   â”œâ”€â”€ send/
â”‚   â”œâ”€â”€ receive/
â”‚   â”œâ”€â”€ history/
â”‚   â””â”€â”€ settings/
â”œâ”€â”€ shared/           # Cross-feature widgets/models
â””â”€â”€ l10n/             # Generated localizations
```

**Rules:**
- Crypto code (`core/crypto/`) â€” **minimal surface, max test coverage, no external deps**
- Feature modules own their data/domain/presentation
- Riverpod for state; `freezed` for immutable models
- No business logic in widgets

## Git Workflow

### Branch Naming

| Type | Format | Example |
|------|--------|---------|
| Feature | `feat/<short-desc>` | `feat/send-max-button` |
| Fix | `fix/<short-desc>` | `fix/sync-crash-on-pause` |
| Refactor | `refactor/<area>` | `refactor/core-crypto` |
| Docs | `docs/<topic>` | `docs/security-md` |
| Chore | `chore/<task>` | `chore/update-deps` |

### Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <imperative summary>

<body (optional)>

<footer (optional)>
```

Types: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `security`

Examples:
```
feat(send): add "max amount" button

fix(crypto): prevent seed leak in error logs

refactor(wallet): extract address generator to core/crypto
```

### Pull Requests

1. **One logical change per PR** â€” split large refactors
2. **Rebase on `main`** before opening (no merge commits)
3. **CI must pass** (analyze, test, build)
4. **Self-review** your diff before requesting review
5. **Link issues** (`Closes #123`, `Relates to #456`)

### Review Criteria

- [ ] `flutter analyze` clean
- [ ] `flutter test` green
- [ ] No secrets in diff
- [ ] Crypto changes have security review
- [ ] UI changes have screenshots
- [ ] Changelog entry (if user-facing)

## Release Process

See `RELEASE.md` (maintainers only).

## Questions?

- Bug: [Issue template](.github/ISSUE_TEMPLATE/bug_report.md)
- Feature: [Feature request](.github/ISSUE_TEMPLATE/feature_request.md)
- Security: [SECURITY.md](SECURITY.md)
- Chat: [Discord](https://discord.gg/kaspium) / [Telegram](https://t.me/kaspium)

---

**By contributing, you agree your contributions are licensed under the MIT License** (see `LICENSE`).
