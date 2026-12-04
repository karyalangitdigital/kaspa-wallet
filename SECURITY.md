# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.3.x   | ✅ Active          |
| < 1.3   | ❌ No longer supported |

Report security issues for the latest release only.

## Reporting a Vulnerability

**Do not open a public issue.** Security vulnerabilities must be reported privately.

### How to Report

Email: **security@kaspium.io** (or create a [GitHub Security Advisory](https://github.com/kaspium/kaspium_wallet/security/advisories/new))

Include:
- Description of the vulnerability
- Steps to reproduce or proof-of-concept
- Impact assessment (what an attacker could achieve)
- Suggested fix (if any)

### Response Timeline

| Phase | Target |
|-------|--------|
| Acknowledgment | ≤ 48 hours |
| Initial assessment | ≤ 5 business days |
| Fix development | ≤ 30 days (critical), ≤ 90 days (non-critical) |
| Coordinated disclosure | After fix is released |

We follow [Coordinated Vulnerability Disclosure](https://en.wikipedia.org/wiki/Coordinated_vulnerability_disclosure). Credit will be given in the release notes (unless you prefer anonymity).

## Scope

This policy covers:
- The Kaspium Wallet mobile app (Android)
- Cryptographic implementations (BIP39, BIP32, BIP340, Schnorr signing)
- Transaction construction and signing
- Secure storage (flutter_secure_storage, encrypted seed/mnemonic)
- RPC/API communication with Kaspa nodes
- Push notification infrastructure

Out of scope:
- Third-party Kaspa nodes / RPC providers
- Underlying OS / device security
- User operational security (phishing, device compromise)

## Security Architecture Highlights

- **Seed phrases / private keys** never leave `flutter_secure_storage` (Android Keystore / iOS Keychain)
- **Signing** happens in-memory via `compute()` isolate; keys not persisted
- **Session keys** rotated on lock/unlock; auto-lock on background
- **FLAG_SECURE** enabled on sensitive screens (prevents screenshots/recording)
- **No analytics / crash reporting** that could leak sensitive data (opt-in only)
- **Dependencies** pinned in `pubspec.lock`; monitored via Dependabot

## Safe Harbor

We authorize good-faith security research on this repository. We will not pursue legal action for:
- Testing that respects this policy
- Reporting vulnerabilities through the channel above
- Not accessing user data or disrupting services