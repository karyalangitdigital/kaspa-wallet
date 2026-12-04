# Kaspium Wallet - Threat Model

## Methodology

Based on STRIDE (Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege) and [OWASP MASVS](https://mas.owasp.org/).

## Assets

| Asset | Classification | Location |
|-------|----------------|----------|
| Seed phrase (BIP39 mnemonic) | **Critical** | `flutter_secure_storage` (encrypted) |
| Derived private keys | **Critical** | In-memory only (during signing) |
| HD master public keys (xpub) | High | `flutter_secure_storage` / Hive |
| Transaction history | Medium | Hive (local DB) |
| UTXO set | Medium | Hive (local DB) |
| Contacts / labels | Low | Hive (local DB) |
| User PIN / biometric secret | High | Android Keystore / `flutter_secure_storage` |
| Session encryption key | High | In-memory, rotated on lock |

## Trust Boundaries

```
┌─────────────────────────────────────────────────────────────────┐
│                         USER DEVICE                              │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────┐  │
│  │   Kaspium App    │  │  Android OS      │  │  Hardware    │  │
│  │  (Flutter/Dart)  │  │  (Keystore,      │  │  (TEE/SE)    │  │
│  │                  │  │   FLAG_SECURE)   │  │              │  │
│  │  core/crypto/    │  │                  │  │  Key storage │  │
│  │  wallet_service/ │  │  Biometric API   │  │  Biometric   │  │
│  │  signer/         │◄─┤                  │  │  verification│  │
│  └────────┬─────────┘  └────────┬─────────┘  └──────┬───────┘  │
│           │                     │                     │         │
│           ▼                     ▼                     ▼         │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              flutter_secure_storage                       │  │
│  │  (AES-256-GCM via Keystore / Keychain)                    │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────┬────────────────────────────────┘
                                 │
                    ┌────────────┴────────────┐
                    ▼                         ▼
           ┌───────────────┐          ┌───────────────┐
           │ Kaspa RPC     │          │ Firebase      │
           │ (wss://)      │          │ (push only)   │
           └───────────────┘          └───────────────┘
```

## Threat Analysis

### T1: Seed Phrase / Private Key Extraction

| Vector | Likelihood | Impact | Mitigation |
|--------|------------|--------|------------|
| Malicious app reads storage | Low | Critical | `flutter_secure_storage` uses Keystore/Keychain; hardware-backed |
| Memory dump during signing | Medium | Critical | Keys derived in `compute()` isolate; zeroed after use |
| Backup/export feature | Low | Critical | No export of seed/private keys; only mnemonic display (FLAG_SECURE) |
| Logcat / crash logs | Low | Critical | No `print()` of sensitive data; `--obfuscate` in release |
| Clipboard sniffing | Medium | High | Mnemonic copy uses secure clipboard; auto-clear not implemented (TODO) |
| Screenshot/recording | Medium | High | `FLAG_SECURE` on seed/PIN screens |

### T2: Transaction Tampering

| Vector | Likelihood | Impact | Mitigation |
|--------|------------|--------|------------|
| MITM on RPC | Medium | High | wss:// only; certificate pinning not implemented (TODO) |
| Malicious RPC node | Medium | High | Multiple fallback nodes; user can add custom nodes |
| UI spoofing (address swap) | Medium | High | Address shown on confirm sheet; QR verification |
| RBF misuse | Low | Medium | RBF opt-in; clear warning |

### T3: Denial of Service

| Vector | Likelihood | Impact | Mitigation |
|--------|------------|--------|------------|
| RPC node down | High | Medium | Multiple nodes; automatic failover |
| Sync stuck (reorg) | Low | Medium | VSPC v2 handles reorgs; pause/resume |
| Storage corruption | Low | High | Hive transactions; Vault encryption |

### T4: Information Disclosure

| Vector | Likelihood | Impact | Mitigation |
|--------|------------|--------|------------|
| Analytics / crash reporting | None | N/A | No analytics SDK; no Sentry by default |
| Push notification content | Low | Medium | Push only contains encrypted payload; decrypted in app |
| Network traffic | Low | Medium | All RPC over wss://; no HTTP |
| Backup files | Low | Medium | No auto-backup of secure storage |

### T5: Elevation of Privilege

| Vector | Likelihood | Impact | Mitigation |
|--------|------------|--------|------------|
| Biometric bypass | Low | High | `local_auth` with `biometricOnly: true`; fallback to PIN |
| PIN brute force | Medium | High | 5 attempts, escalating lockout (1 min → 5 → 15 min → 24 h) enforced in `PinLockout`; deadlines stored as ISO-8601 UTC so they survive locale changes |
| Root/jailbreak | Medium | High | No root detection (Flutter limitation); Keystore hardware-backed |

### T6: Supply Chain

| Vector | Likelihood | Impact | Mitigation |
|--------|------------|--------|------------|
| Malicious pub dependency | Medium | Critical | `pubspec.lock` pinned; Dependabot; review new deps |
| Compromised build machine | Low | Critical | CI on GitHub Actions; signed releases |
| Malicious Flutter SDK | Very Low | Critical | Official channels only; version pinned |

## Security Controls Summary

| Control | Implementation | Status |
|---------|----------------|--------|
| Encrypted storage | `flutter_secure_storage` (AES-256-GCM, Keystore/Keychain) | ✅ |
| In-memory key isolation | `compute()` isolate for signing | ✅ |
| No sensitive logging | Code review; `--obfuscate` | ✅ |
| Screen capture prevention | `FLAG_SECURE` on sensitive routes | ✅ |
| Biometric auth | `local_auth` (fingerprint/face) | ✅ |
| Auto-lock | Background listener + session key rotation | ✅ |
| Certificate pinning | Not implemented | ❌ TODO |
| Root detection | Not implemented | ❌ TODO |
| Clipboard auto-clear | Not implemented | ❌ TODO |
| PIN lockout | 5 attempts, escalating cooldown (1 min → 24 h), UTC deadlines | ✅ |
| Dependency scanning | Dependabot + dependency review + CodeQL | ✅ |
| Secret scanning | gitleaks over full history in CI | ✅ |
| Reproducible builds | `--obfuscate --split-debug-info` | ✅ |

## Incident Response

1. **Key compromise suspected** → User: uninstall, reinstall, restore from mnemonic on clean device
2. **RPC node compromised** → Switch node in Settings; report to node operator
3. **Vulnerability in crypto code** → Security advisory (SECURITY.md); forced update via Play Store
4. **Supply chain compromise** → Revoke signing key; rebuild from clean source; new release

## Compliance Notes

- **Non-custodial**: We never hold user keys
- **GDPR**: No personal data collected; no analytics
- **Financial regulation**: Not a VASP; no KYC/AML
- **Export controls**: Cryptography (BIP340/Schnorr) — publicly available algorithms

## Review Schedule

| Review | Frequency | Owner |
|--------|-----------|-------|
| Threat model | Per major release | Security lead |
| Dependency audit | Weekly (Dependabot) + per release | Maintainers |
| Crypto code review | Per change to `core/crypto/` | 2 maintainers |
| Penetration test | Annual (budget permitting) | External |