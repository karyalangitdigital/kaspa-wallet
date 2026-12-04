# Kaspium Wallet - Release Process

## Versioning

**Scheme**: `MAJOR.MINOR.PATCH` (SemVer)
- `MAJOR`: Breaking changes (wallet format, API)
- `MINOR`: Features, non-breaking
- `PATCH`: Bug fixes, security

**Flutter version**: `pubspec.yaml` → `version: 1.3.0+21`
- `1.3.0` = SemVer (displayed to users)
- `+21` = Build number (Play Store versionCode)

## Pre-Release Checklist

### 1. Code Complete
- [ ] All PRs merged to `main`
- [ ] `flutter analyze` → **zero issues**
- [ ] `flutter test` → **all pass** (630+ tests)
- [ ] `flutter build apk --debug` → succeeds
- [ ] Manual smoke test on device (send, receive, backup, lock)

### 2. Security
- [ ] No secrets in git history (`git log --all --full-history -- "**/*.jks" "**/key.properties" "**/google-services.json"`)
- [ ] `SECURITY.md` up to date
- [ ] Dependencies scanned (`flutter pub outdated`, Dependabot PRs merged)

### 3. Changelog
- [ ] `CHANGELOG.md` updated with user-facing changes
- [ ] Categories: Features, Bug Fixes, Security, Maintenance, Docs, Performance
- [ ] Links to PRs/issues

### 4. Translation
- [ ] All 42 locales complete (`flutter pub run intl_utils:generate`)
- [ ] No missing strings in `lib/l10n/`

### 5. Android Signing Config (Local)
```bash
# android/key.properties (gitignored)
storePassword=<keystore_password>
keyPassword=<key_password>
keyAlias=upload
storeFile=../upload-keystore.jks
```
- Keystore: `android/app/upload-keystore.jks` (gitignored)
- **Never commit** these files

### 6. Firebase (Optional)
- `android/app/google-services.json` for push notifications (gitignored)

## Release Steps (Automated via GitHub Actions)

### 1. Create Version Tag
```bash
# Update pubspec.yaml version
# version: 1.3.1+22

git add pubspec.yaml CHANGELOG.md
git commit -m "chore(release): v1.3.1"
git tag -a v1.3.1 -m "Release v1.3.1"
git push origin main --tags
```

### 2. GitHub Actions `release.yml` Triggers
On tag push `v*`:
1. **Build Android Release**
   - Decode keystore from `ANDROID_KEYSTORE_BASE64` secret
   - Create `key.properties` from secrets
   - `flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols`
   - `flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols`
2. **Generate Changelog** from PR labels
3. **Create GitHub Release** with APK + AAB artifacts

### 3. Required GitHub Secrets
| Secret | Source |
|--------|--------|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` |
| `ANDROID_STORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_PASSWORD` | Key password |

### 4. Verify Artifacts
- Download APK/AAB from GitHub Release
- Install APK on test device: `adb install app-release.apk`
- Verify: app opens, wallet restores, send/receive works

## Play Store Upload (Manual)

### 1. Internal Testing Track
```bash
# Upload AAB to Play Console > Testing > Internal testing
# Add testers (emails)
# Rollout 100%
```

### 2. Closed / Open Testing
- Promote from Internal → Closed → Open
- Collect feedback, fix crashes

### 3. Production Release
- Promote to Production
- Staged rollout: 10% → 50% → 100%
- Monitor: Crashlytics (if enabled), Play Console vitals

## Rollback Procedure

### GitHub Release
- Delete GitHub Release (keeps tag)
- Or create new patch release `v1.3.1-rollback.1`

### Play Store
1. **Halt rollout** in Play Console
2. **Re-upload previous AAB** (keep versionCode!)
3. **Or** build new patch with higher versionCode:
   ```bash
   # version: 1.3.1+23 (higher build number)
   flutter build appbundle --release
   ```

## Post-Release

- [ ] Announce on Discord/Telegram/Twitter
- [ ] Update website (kaspium.io) if needed
- [ ] Monitor crash reports (Play Console, Firebase if enabled)
- [ ] Tag `CHANGELOG.md` with release date

## Emergency Security Release

If critical vulnerability found:
1. Fix on `main` or `hotfix/v1.3.x`
2. Skip full QA — only security fix + regression test
3. Tag `v1.3.1-security.1`
4. CI builds + releases automatically
5. Force update via Play Store (immediate rollout)

## Local Release Build (Maintainers Only)

```bash
# 1. Ensure clean repo
git status  # must be clean

# 2. Have key.properties + google-services.json locally

# 3. Build
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols

# 4. Artifacts
# APK: build/app/outputs/flutter-apk/app-release.apk
# AAB: build/app/outputs/bundle/release/app-release.aab
# Symbols: build/app/outputs/symbols/ (upload to Play Console for crash symbolication)
```

## Version History

| Version | Date | Notes |
|---------|------|-------|
| 1.3.0 | 2025-xx-xx | Current |
| 1.2.x | 2024-xx-xx | VSPC v2 sync, compound UTXO |
| 1.1.x | 2024-xx-xx | Multi-wallet, biometric lock |
| 1.0.x | 2023-xx-xx | Initial release |

---

**Remember**: The signing key (`upload-keystore.jks`) is **irreplaceable**. If lost, you cannot update the app on Play Store. Store backups in multiple secure locations (password manager, encrypted USB, etc.).