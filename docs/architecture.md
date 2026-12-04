# Kaspium Wallet - Architecture Documentation

## Overview

Kaspium is a non-custodial Kaspa wallet for Android (iOS removed). Written in Dart/Flutter with Riverpod state management.

## High-Level Layers

```
┌─────────────────────────────────────────────────────────────┐
│                      Presentation Layer                      │
│  features/*/presentation  │  shared/widgets  │  screens/    │
├─────────────────────────────────────────────────────────────┤
│                       Domain Layer                           │
│  features/*/domain      │  core/crypto       │  core/error  │
├─────────────────────────────────────────────────────────────┤
│                        Data Layer                            │
│  features/*/data        │  core/network      │  core/storage│
├─────────────────────────────────────────────────────────────┤
│                    Platform / External                        │
│  flutter_secure_storage │  Kaspa RPC (wss)   │  Firebase    │
└─────────────────────────────────────────────────────────────┘
```

## Core Modules

### `core/crypto/` — **Security Critical**
- **BIP39**: Mnemonic generation, validation, seed derivation
- **BIP32**: HD key derivation (Kaspa path: `m/44'/111111'/0'`, Legacy: `m/44'/972/0'`)
- **BIP340/Schnorr**: Transaction signing (isolated in `compute()` isolate)
- **Encryption**: AES-256-CBC/PKCS7 + PBKDF2 (SHA-256) for seed storage
- **Key isolation**: Private keys **never persisted**, derived ephemerally during signing

### `core/network/`
- `RpcService`: WebSocket JSON-RPC to Kaspa nodes
- `JsonClient`: HTTP client with interceptors
- Connection pooling, retry, fallback nodes

### `core/storage/`
- `Vault`: Wrapper around `flutter_secure_storage` (Android Keystore / iOS Keychain)
- `WalletVault`: Encrypted mnemonic/seed storage per wallet
- `Hive` boxes for non-sensitive cached data (UTXOs, tx history, contacts)

### `kaspa/`
- `transaction/`: UTXO selection, tx building, mass calc, signing, sighash
- `wallet_service/`: High-level send/receive, address generation, balance
- `types/`: Address, Amount, Utxo, Transaction, Network

## Feature Modules (each: data/domain/presentation)

| Feature | Responsibility |
|---------|----------------|
| `onboarding/` | Create/import wallet, mnemonic backup, PIN setup |
| `wallet/` | Balance, addresses, account management |
| `send/` | UTXO selection, fee estimation, confirm sheet, RBF |
| `receive/` | Address display, QR, payment URI |
| `history/` | Transaction list, filters, sync status |
| `settings/` | Currency, language, lock, biometrics, node selection |
| `contacts/` | Address book with labels |
| `utxos/` | Custom UTXO selection, compounding |

## State Management

- **Riverpod** (`flutter_riverpod`, `riverpod_generator`, `hooks_riverpod`)
- Providers in `*_providers.dart`, notifiers in `*_notifier.dart`
- Immutable state via `freezed` (`*_state.freezed.dart`)
- Code-gen: `flutter pub run build_runner build`

## Data Flow: Send Transaction

```
User Input (SendSheet)
    │
    ▼
SendTx (WalletService.createSendTx)
    │  - Select UTXOs (greedy + change)
    │  - Calculate fee (mass × feeRate)
    │  - Build unsigned tx
    ▼
SendConfirmSheet (user confirms)
    │
    ▼
WalletSigner.sign() → WalletAuthNotifier.sign()
    │  - Derive private key in isolate (compute)
    │  - Schnorr sign (BIP340)
    │  - Return signature
    ▼
RpcService.submitTransaction()
    │
    ▼
TxCacheService + AddressTxSyncer (background sync)
```

## Security Boundaries

```
┌──────────────────────────────────────────┐
│           TRUSTED CODE BASE               │
│  core/crypto/  wallet_service/  signer/   │
│  - No external deps except pointycastle   │
│  - 100% unit test coverage target         │
│  - Audit log: no print(), no analytics    │
└──────────────────────────────────────────┘
                    │
                    ▼
┌──────────────────────────────────────────┐
│         APPLICATION LAYER                 │
│  features/*  screens/  widgets/  AI       │
│  - Standard Flutter/Dart practices        │
│  - No direct crypto access                │
└──────────────────────────────────────────┘
```

## Background Sync

- `AddressTxSyncer`: Page-walk RPC (`getBlockDagInfo` → `getAddressesTransactions`)
- Pauses on background (`pause()`/`resume()`), cursor persisted
- `TxCacheService`: Dedupe, index by wallet tx ID, notify UI via Riverpod
- VSPC v2 (Virtual Selected Parent Chain) for reorg handling

## Build & Release

- **Debug**: `flutter build apk --debug`
- **Release**: `flutter build apk --release --obfuscate --split-debug-info=...`
- **AAB**: `flutter build appbundle --release --obfuscate --split-debug-info=...`
- Signing: `android/key.properties` + `upload-keystore.jks` (GitHub Secrets in CI)
- Obfuscation + split debug info for Play Store symbolication

## Dependencies (Key)

| Category | Packages |
|----------|----------|
| State | `flutter_riverpod`, `riverpod_generator`, `hooks_riverpod`, `freezed_annotation` |
| Crypto | `pointycastle`, `bip39`, `bip32` (local implementations) |
| Storage | `flutter_secure_storage`, `hive`, `hive_flutter` |
| Network | `web_socket_channel`, `http` |
| Codegen | `build_runner`, `freezed`, `json_serializable`, `riverpod_generator` |
| UI | `flutter_hooks`, `oktoast`, `go_router` |

## Testing Strategy

| Layer | Tool | Coverage Target |
|-------|------|-----------------|
| `core/crypto/` | `flutter_test` | 100% |
| `kaspa/` | `flutter_test` | >90% |
| Features | `flutter_test` (unit + widget) | >80% |
| E2E | `integration_test` | Critical paths only |

## Future Considerations

- iOS support (re-add `ios/` with CocoaPods, Fastlane)
- Hardware wallet (Ledger, Keystone) via `core/crypto/` abstraction
- Multi-account (BIP44 account index)
- Watch-only mode (xpub only)
- Kotlin/Swift platform channels for biometric auth