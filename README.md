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
    <img src="https://img.shields.io/badge/Flutter-3.27%2B-blue?logo=flutter" alt="Flutter Version">
  </a>
  <a href="https://dart.dev">
    <img src="https://img.shields.io/badge/Dart-3.4%2B-blue?logo=dart" alt="Dart Version">
  </a>
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/SECURITY.md">
    <img src="https://img.shields.io/badge/Security-Policy-green" alt="Security Policy">
  </a>
</p>

<p align="center">
  <a href="https://kaspium.io"><strong>Website</strong></a> •
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/CONTRIBUTING.md"><strong>Contributing</strong></a> •
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/docs/architecture.md"><strong>Architecture</strong></a> •
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/blob/main/SECURITY.md"><strong>Security</strong></a> •
  <a href="https://github.com/karyalangitdigital/kaspa-wallet/releases"><strong>Releases</strong></a>
</p>

---

## 📱 Overview

Kaspium is a **non-custodial**, **open-source** wallet for the **Kaspa (KAS)** blockchain. Built with Flutter for Android, it gives you full control over your keys and funds — no third party can access your assets.

| Feature | Description |
|---------|-------------|
| 🔐 **Non-Custodial** | Your keys, your coins. Seed phrases never leave your device. |
| 🛡️ **Hardware-Backed Security** | Encrypted storage via Android Keystore / `flutter_secure_storage`. |
| ⚡ **Fast & Lightweight** | Native Flutter performance, no bloat. |
| 🌐 **Multi-Language** | 42 locales supported. |
| 💰 **Advanced Features** | UTXO management, RBF, compounding, custom fee rates. |
| 🤖 **AI Assistant** | Built-in Kaspa knowledge base (optional). |

> **Note:** iOS/macOS targets are currently not maintained. Android is the primary platform.

---

## 🚀 Quick Start

### Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Flutter SDK | `>=3.27.0 <4.0.0` | [FVM](https://fvm.app) recommended |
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

## 🏗️ Building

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

## 🧪 Testing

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

## 🔄 CI/CD Pipeline

This project uses **GitHub Actions** for automated quality gates and releases.

| Workflow | Trigger | Jobs |
|----------|---------|------|
| **[CI](.github/workflows/ci.yml)** | Push/PR to `main` | `analyze` → `test` → `build-android` → `format` |
| **[Release](.github/workflows/release.yml)** | Tag `v*` | `build-android` → `generate-changelog` → `create-release` |
| **[Dependabot](.github/dependabot.yml)** | Weekly (Mon 06:00 UTC) | Auto-PR for pub & GitHub Actions updates |

### CI Checks (must pass)
- ✅ `flutter analyze` — zero errors
- ✅ `flutter test` — all 630+ tests pass
- ✅ `flutter build apk --debug` — successful build
- ✅ `dart format --set-exit-if-changed` — consistent formatting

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

## 🔒 Security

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

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [Architecture](docs/architecture.md) | High-level layers, data flow, module map |
| [Threat Model](docs/threat-model.md) | STRIDE analysis, mitigations, security controls |
| [Release Process](docs/release.md) | Versioning, build steps, rollback, Play Store upload |
| [Contributing](CONTRIBUTING.md) | Dev setup, code standards, git workflow, PR checklist |
| [Changelog](CHANGELOG.md) | Version history |

---

## 🛠️ Scripts

| Script | Purpose |
|--------|---------|
| `./scripts/build_debug.sh` | Build debug APK |
| `./scripts/build_release.sh` | Build signed release APK + AAB |
| `./scripts/codegen.sh` | Run code generation (freezed, json_serializable, riverpod) |

---

## 🏗️ Architecture Snapshot

```
lib/
├── app/                    # Router, theme, bootstrap, DI
├── core/
│   ├── crypto/             # BIP39, BIP32, BIP340, encryption (AUDITED)
│   ├── network/            # RPC/WebSocket clients
│   ├── storage/            # Vault, WalletVault, Hive boxes
│   └── error/              # Error types & handling
├── features/
│   ├── onboarding/         # Create/import wallet, backup, PIN
│   ├── wallet/             # Balance, addresses, accounts
│   ├── send/               # UTXO selection, fee, confirm, RBF
│   ├── receive/            # Address display, QR, payment URI
│   ├── history/            # Transaction list, sync status
│   ├── settings/           # Currency, language, lock, nodes
│   ├── contacts/           # Address book
│   └── utxos/              # Custom UTXO selection, compounding
├── shared/                 # Cross-feature widgets/models
└── l10n/                   # Generated localizations (42 locales)
```

**State Management:** Riverpod (`flutter_riverpod`, `riverpod_generator`, `hooks_riverpod`)  
**Immutable Models:** Freezed + json_serializable  
**Code Gen:** `build_runner` → `flutter pub run build_runner build --delete-conflicting-outputs`

---

## 🤝 Contributing

We welcome contributions! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

### Quick Checklist
- [ ] `flutter analyze` — zero errors
- [ ] `flutter test` — all pass
- [ ] `dart format` — clean
- [ ] No secrets in diff
- [ ] Conventional commit message (`feat:`, `fix:`, `refactor:`, etc.)
- [ ] Branch rebased on `main`
- [ ] Changelog entry (if user-facing)

### Community
- 💬 Discord: [discord.gg/kaspium](https://discord.gg/kaspium)
- 📢 Telegram: [t.me/kaspium](https://t.me/kaspium)
- 🐛 Issues: [GitHub Issues](https://github.com/karyalangitdigital/kaspa-wallet/issues)

---

## 📄 License

MIT License — see [LICENSE](LICENSE)

```
Copyright (c) 2018-2021 Appditto LLC
Copyright (c) 2022-2025 Kaspium Wallet Authors
Copyright (c) 2025 PT. KARYA LANGIT DIGITAL
```

---

## 🙏 Acknowledgments

- **Kaspa** — The fastest, most scalable Layer-1 PoW blockchain
- **Flutter** — Beautiful native apps from a single codebase
- **Riverpod** — Compile-safe reactive state management
- **PointyCastle** — Dart cryptography library
- **Natrium** — Original Nano wallet (Kaspium's ancestor)

---

<p align="center">
  <strong>Built with ❤️ for the Kaspa community</strong>
</p>

<p align="center">
  <a href="https://kaspium.io">kaspium.io</a> •
  <a href="https://kaspa.org">kaspa.org</a> •
  <a href="https://github.com/karyalangitdigital/kaspa-wallet">GitHub</a>
</p>