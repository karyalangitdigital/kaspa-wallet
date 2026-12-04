<p align="center">
  <img src="assets/icon/kaspium_logo.png" alt="Kaspium Logo" width="120" height="120">
</p>

<h1 align="center">Kaspium Wallet</h1>

<p align="center">
  <strong>The Ultimate Self-Custodial Wallet for the Kaspa Network</strong>
</p>

<p align="center">
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/actions/workflows/ci.yml">
    <img src="https://github.com/karyalangitdigital/kaspa-wallet/actions/workflows/ci.yml/badge.svg" alt="CI Status">
  </a>
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/releases">
    <img src="https://img.shields.io/github/v/release/karyalangitdigital/kaspa-wallet?label=Latest%20Release" alt="Latest Release">
  </a>
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/karyalangitdigital/kaspa-wallet" alt="License">
  </a>
  <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Flutter-3.50%2B-blue?logo=flutter" alt="Flutter Version">
  </a>
  <a href="https://dart.dev">
    <img src="https://img.shields.io/badge/Dart-3.4%2B-blue?logo=dart" alt="Dart Version">
  </a>
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/SECURITY.md">
    <img src="https://img.shields.io/badge/Security-Policy-green" alt="Security Policy">
  </a>
</p>

<p align="center">
  <a href="https://kaspium.io"><strong>Website</strong></a> â€¢
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/CONTRIBUTING.md"><strong>Contributing</strong></a> â€¢
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/docs/architecture.md"><strong>Architecture</strong></a> â€¢
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/SECURITY.md"><strong>Security</strong></a> â€¢
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/releases"><strong>Releases</strong></a>
</p>

---

## ðŸ“± Overview

Kaspium is a **non-custodial**, **open-source** wallet for the **Kaspa (KAS)** blockchain. Built with Flutter for Android, it gives you full control over your keys and funds â€” no third party can access your assets.

| Feature | Description |
|---------|-------------|
| ðŸ” **Non-Custodial** | Your keys, your coins. Seed phrases never leave your device. |
| ðŸ›¡ï¸ **Hardware-Backed Security** | Encrypted storage via Android Keystore / `flutter_secure_storage`. |
| âš¡ **Fast & Lightweight** | Native Flutter performance, no bloat. |
| ðŸŒ **Multi-Language** | 42 locales supported. |
| ðŸ’° **Advanced Features** | UTXO management, RBF, compounding, custom fee rates. |
| ðŸ¤– **AI Assistant** | Built-in Kaspa knowledge base (optional). |

> **Note:** iOS/macOS targets are currently not maintained. Android is the primary platform.

---

## ðŸš€ Quick Start

### Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Flutter SDK | `>=3.44.0 <4.0.0` | [FVM](https://fvm.app) recommended |
| Android Studio | Latest stable | [Download](https://developer.android.com/studio) |
| JDK | 17 | Bundled with Android Studio |
| Git | Latest | [Download](https://git-scm.com/) |

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/karyalangitdigital/kaspa-wallet.git
cd kaspa-wallet

# 2. Pin Flutter version (if using FVM)
fvm install && fvm use

# 3. Install dependencies
fvm flutter pub get

# 4. Generate code (freezed, json_serializable, riverpod)
fvm flutter pub run build_runner build --delete-conflicting-outputs
# or use script
./scripts/codegen.sh

# 5. Run on device/emulator
fvm flutter run
```

---

## ðŸ—ï¸ Building

### Debug APK
```bash
fvm flutter build apk --debug
# or
./scripts/build_debug.sh
```
Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK / AAB (Play Store)

Requires signing configuration (see [`.env.example`](.env.example)):

```bash
# 1. Prepare signing files (never commit these!)
#    - android/key.properties
#    - android/app/upload-keystore.jks

# 2. Build
fvm flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
fvm flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
# or
./scripts/build_release.sh
```

| Artifact | Path |
|----------|------|
| APK | `build/app/outputs/flutter-apk/app-release.apk` |
| AAB | `build/app/outputs/bundle/release/app-release.aab` |
| Debug Symbols | `build/app/outputs/symbols/` (upload to Play Console) |

### Push Notifications (Optional)
Place your `google-services.json` from Firebase Console into `android/app/`. Without it, the app works fully but push notifications are disabled.

---

## ðŸ§ª Testing

```bash
# Unit + Widget tests (630+ tests)
fvm flutter test

# Integration tests (requires device/emulator)
fvm flutter test integration_test/

# Generate coverage report
fvm flutter test --coverage
# View: genhtml coverage/lcov.info -o coverage/html
```

---

## ðŸ”„ CI/CD Pipeline

This project uses **GitHub Actions** for automated quality gates and releases.

| Workflow | Trigger | Jobs |
|----------|---------|------|
| **[CI](.github/workflows/ci.yml)** | Push/PR to `main` | `analyze` â†’ `test` â†’ `build-android` â†’ `format` |
| **[Release](.github/workflows/release.yml)** | Tag `v*` | `build-android` â†’ `generate-changelog` â†’ `create-release` |
| **[Dependabot](.github/dependabot.yml)** | Weekly (Mon 06:00 UTC) | Auto-PR for pub & GitHub Actions updates |

### CI Checks (must pass)
- âœ… `flutter analyze` â€” zero errors
- âœ… `flutter test` â€” all 630+ tests pass
- âœ… `flutter build apk --debug` â€” successful build
- âœ… `dart format --set-exit-if-changed` â€” consistent formatting

### Release Process
```bash
# 1. Update version in pubspec.yaml (e.g., 1.3.1+22)
# 2. Update CHANGELOG.md
# 3. Commit & tag
git add pubspec.yaml CHANGELOG.md
git commit -m "chore(release): v1.3.1"
git tag -a v1.3.1 -m "Release v1.3.1"
git push origin main --tags
```
GitHub Actions will automatically:
1. Build signed APK + AAB with obfuscation
2. Generate changelog from PR labels
3. Create GitHub Release with artifacts

---

## ðŸ”’ Security

**Kaspium takes security seriously.** See [SECURITY.md](SECURITY.md) for our vulnerability disclosure policy.

### Key Security Properties

| Property | Implementation |
|----------|----------------|
| **Seed Storage** | AES-256-CBC + PBKDF2 (SHA-256) in `flutter_secure_storage` (Android Keystore) |
| **Private Keys** | Never persisted; derived ephemerally in isolate during signing |
| **Signing** | Schnorr/BIP340 via `compute()` isolate |
| **Screen Protection** | `FLAG_SECURE` on mnemonic/PIN screens (blocks screenshots/recording) |
| **Auto-Lock** | Session key rotation on background; configurable timeout |
| **No Telemetry** | Zero analytics, crash reporting, or tracking by default |
| **Supply Chain** | `pubspec.lock` pinned; Dependabot monitoring; manual review for new deps |

### Reporting Vulnerabilities
**Do not open public issues.** Email: **security@kaspium.io** or use [GitHub Security Advisories](https://github.com/karyalangitdigital/kaspa-wallet/security/advisories/new).

---

## ðŸ“š Documentation

| Document | Description |
|----------|-------------|
| [Architecture](docs/architecture.md) | High-level layers, data flow, module map |
| [Threat Model](docs/threat-model.md) | STRIDE analysis, mitigations, security controls |
| [Release Process](docs/release.md) | Versioning, build steps, rollback, Play Store upload |
| [Contributing](CONTRIBUTING.md) | Dev setup, code standards, git workflow, PR checklist |
| [Changelog](CHANGELOG.md) | Version history |

---

## ðŸ› ï¸ Scripts

| Script | Purpose |
|--------|---------|
| `./scripts/build_debug.sh` | Build debug APK |
| `./scripts/build_release.sh` | Build signed release APK + AAB |
| `./scripts/codegen.sh` | Run code generation (freezed, json_serializable, riverpod) |
| `scripts/create_github_release.py` | Attach signed APK/AAB to a GitHub release (`GITHUB_TOKEN=... python scripts/create_github_release.py --tag v1.3.1 --name "..."`) |

---

## ðŸ—ï¸ Architecture Snapshot

```
lib/
â”œâ”€â”€ app/                    # Router, theme, bootstrap, DI
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ crypto/             # BIP39, BIP32, BIP340, encryption (AUDITED)
â”‚   â”œâ”€â”€ network/            # RPC/WebSocket clients
â”‚   â”œâ”€â”€ storage/            # Vault, WalletVault, Hive boxes
â”‚   â””â”€â”€ error/              # Error types & handling
â”œâ”€â”€ features/
â”‚   â”œâ”€â”€ onboarding/         # Create/import wallet, backup, PIN
â”‚   â”œâ”€â”€ wallet/             # Balance, addresses, accounts
â”‚   â”œâ”€â”€ send/               # UTXO selection, fee, confirm, RBF
â”‚   â”œâ”€â”€ receive/            # Address display, QR, payment URI
â”‚   â”œâ”€â”€ history/            # Transaction list, sync status
â”‚   â”œâ”€â”€ settings/           # Currency, language, lock, nodes
â”‚   â”œâ”€â”€ contacts/           # Address book
â”‚   â””â”€â”€ utxos/              # Custom UTXO selection, compounding
â”œâ”€â”€ shared/                 # Cross-feature widgets/models
â””â”€â”€ l10n/                   # Generated localizations (42 locales)
```

**State Management:** Riverpod (`flutter_riverpod`, `riverpod_generator`, `hooks_riverpod`)  
**Immutable Models:** Freezed + json_serializable  
**Code Gen:** `build_runner` â†’ `flutter pub run build_runner build --delete-conflicting-outputs`

---

## ðŸ¤ Contributing

We welcome contributions! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

### Quick Checklist
- [ ] `flutter analyze` â€” zero errors
- [ ] `flutter test` â€” all pass
- [ ] `dart format` â€” clean
- [ ] No secrets in diff
- [ ] Conventional commit message (`feat:`, `fix:`, `refactor:`, etc.)
- [ ] Branch rebased on `main`
- [ ] Changelog entry (if user-facing)

### Community
- ðŸ’¬ Discord: [discord.gg/kaspium](https://discord.gg/kaspium)
- ðŸ“¢ Telegram: [t.me/kaspium](https://t.me/kaspium)
- ðŸ› Issues: [GitHub Issues](https://github.com/karyalangitdigital/kaspa-wallet/issues)

---

## ðŸ“„ License

MIT License â€” see [LICENSE](LICENSE)

```
Copyright (c) 2018-2021 Appditto LLC
Copyright (c) 2022-2025 Kaspium Wallet Authors
Copyright (c) 2025 PT. KARYA LANGIT DIGITAL
```

---

## ðŸ™ Acknowledgments

- **Kaspa** â€” The fastest, most scalable Layer-1 PoW blockchain
- **Flutter** â€” Beautiful native apps from a single codebase
- **Riverpod** â€” Compile-safe reactive state management
- **PointyCastle** â€” Dart cryptography library
- **Natrium** â€” Original Nano wallet (Kaspium's ancestor)

---

<p align="center">
  <strong>Built with â¤ï¸ for the Kaspa community</strong>
</p>

<p align="center">
  <a href="https://kaspium.io">kaspium.io</a> â€¢
  <a href="https://kaspa.org">kaspa.org</a> â€¢
  <a href="https://github.com/karyalangitdigital/kaspa-wallet">GitHub</a>
</p>
