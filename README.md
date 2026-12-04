# Kaspium - a non-custodial wallet for Kaspa blockDAG

## What is Kaspium?

Kaspium is a non-custodial wallet for Kaspa, available for Android. It is written in [Dart](https://dart.dev) using [Flutter](https://flutter.dev).

| Link | Description |
| :----- | :------ |
| [kaspium.io](https://kaspium.io) | Kaspium Homepage |
| [kaspa.org](https://kaspa.org) | Kaspa Blockchain Homepage |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup, code standards, and git workflow.

- Fork the repository and clone it to your local machine
- Install Flutter SDK (>=3.44.0 <4.0.0) — recommend [FVM](https://fvm.app)
- Run `flutter pub get` then `flutter pub run build_runner build --delete-conflicting-outputs`

## Building

### Android Debug
```bash
flutter build apk --debug
# or use script
./scripts/build_debug.sh
```

### Android Release (requires signing config)
```bash
# 1. Create android/key.properties and android/app/upload-keystore.jks (see .env.example)
# 2. Build
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
# or use script
./scripts/build_release.sh
```

Push notifications need a Firebase project: place your own `google-services.json` in `android/app/`. Without it the app builds and works normally, but enabling notifications will fail.

### Code Generation
```bash
flutter pub run build_runner build --delete-conflicting-outputs
# or
./scripts/codegen.sh
```

### Run on Device/Emulator
```bash
flutter run
```

## Testing

```bash
# Unit + widget tests
flutter test

# Integration tests (requires device/emulator)
flutter test integration_test/
```

## CI/CD

This project uses GitHub Actions:

- **CI** (`.github/workflows/ci.yml`): Runs on every push/PR to `main`
  - `flutter analyze` (fails on errors)
  - `flutter test` (with coverage)
  - `flutter build apk --debug` (artifact upload)
  - `dart format` check

- **Release** (`.github/workflows/release.yml`): Triggered by version tag `v*`
  - Builds signed APK + AAB with obfuscation
  - Generates changelog from PR labels
  - Creates GitHub Release with artifacts

- **Dependabot** (`.github/dependabot.yml`): Weekly dependency updates for pub & GitHub Actions

## Security

See [SECURITY.md](SECURITY.md) for vulnerability disclosure policy.

- Non-custodial: keys never leave your device
- Seed phrases encrypted with AES-256 + PBKDF2 in `flutter_secure_storage` (Android Keystore)
- Signing happens in-memory via isolate; keys not persisted
- `FLAG_SECURE` on sensitive screens (prevents screenshots)
- No analytics / crash reporting by default

## Documentation

| File | Description |
|------|-------------|
| [docs/architecture.md](docs/architecture.md) | High-level architecture, layers, data flow |
| [docs/threat-model.md](docs/threat-model.md) | STRIDE threat model, mitigations |
| [docs/release.md](docs/release.md) | Release process, versioning, rollback |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Dev setup, code standards, git workflow |
| [CHANGELOG.md](CHANGELOG.md) | Version history |

## Scripts

| Script | Purpose |
|--------|---------|
| `scripts/build_debug.sh` | Build debug APK |
| `scripts/build_release.sh` | Build signed release APK + AAB |
| `scripts/codegen.sh` | Run code generation (freezed, json_serializable, riverpod) |

## License

MIT License — see [LICENSE](LICENSE)

Copyright (c) 2018-2021 Appditto LLC, 2022-2025 Kaspium Wallet authors, 2025 PT. KARYA LANGIT DIGITAL