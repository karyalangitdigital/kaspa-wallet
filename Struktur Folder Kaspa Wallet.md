# Struktur Folder Kaspa Wallet

> Catatan: penilaian ini hanya berdasarkan folder tingkat atas. Isi `lib/`, `test/`, dan `.github/` belum terlihat, jadi langkah pertama agent adalah audit.

## 1. Penilaian Singkat

Untuk aplikasi Flutter tunggal tanpa backend di repo, **folder root tidak perlu diubah besar-besaran**. Monorepo `apps/` + `services/` + `infra/` berlebihan. Yang menentukan kualitas "sekelas perusahaan besar" ada di dalam `lib/`, di keamanan, dan di proses CI/rilis.

### Yang sudah baik
- `l10n.yaml` dan `TRANSLATORS.md` (lokalisasi)
- `build.yaml` (codegen) dan `analysis_options.yaml`
- `CHANGELOG.md`, `LICENSE`, `README.md`
- `test/` dan `.github/`

### Yang kurang untuk aplikasi dompet kripto
1. **Tidak ada `SECURITY.md` dan `CONTRIBUTING.md`.** Untuk wallet, kebijakan pelaporan celah keamanan wajib ada.
2. **Tidak ada `docs/`** untuk arsitektur, model ancaman (threat model), dan keputusan teknis.
3. **Tidak ada `scripts/`** dan `.env.example`. Konfigurasi dan perintah build belum terdokumentasi.
4. **Tidak ada `integration_test/`.** Alur kirim dan terima koin perlu tes end-to-end.
5. **`ios/` tidak terlihat.** Jika iOS target, platformnya belum dibuat.
6. **`.idea/` dan `build/` ada di folder.** Pastikan keduanya ada di `.gitignore`.
7. **230 isu `flutter analyze`**, kebanyakan deprecated (`package:flutter/material.dart` dan sejenisnya). Standar perusahaan: nol isu, dijaga lewat CI.
8. **178 perubahan belum di-commit.** Commit atau simpan dulu sebelum refactor.

---

## 2. Struktur Target

```
kaspa_wallet/
├── lib/
│   ├── main.dart
│   ├── app/              # router, theme, bootstrap, DI
│   ├── core/
│   │   ├── crypto/       # kunci, mnemonic, signing (terisolasi)
│   │   ├── network/      # klien RPC/REST, interceptor
│   │   ├── storage/      # secure storage, database lokal
│   │   ├── error/
│   │   ├── utils/
│   │   └── constants/
│   ├── features/
│   │   ├── onboarding/   # tiap fitur: data/ domain/ presentation/
│   │   ├── wallet/       # saldo, alamat
│   │   ├── send/
│   │   ├── receive/
│   │   ├── history/
│   │   └── settings/
│   ├── shared/           # widget dan model lintas fitur
│   └── l10n/             # file .arb
├── test/                 # unit + widget, struktur mirror lib/
├── integration_test/
├── android/              # ios/ jika dibutuhkan
├── assets/
├── fonts/
├── docs/                 # architecture.md, threat-model.md, release.md
├── scripts/              # build, rilis, generate kode
├── .github/
│   ├── workflows/        # ci.yml, release.yml
│   ├── dependabot.yml
│   ├── ISSUE_TEMPLATE/
│   └── PULL_REQUEST_TEMPLATE.md
├── .env.example
└── README, CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT, TRANSLATORS, LICENSE
```

---

## 3. Standar Keamanan Khusus Wallet

| Area | Aturan |
|------|--------|
| **Kriptografi** | Semua kode kunci, mnemonic, dan penandatanganan ada di `core/crypto/`. Satu modul yang mudah diaudit dan dites ketat. |
| **Seed phrase / private key** | Hanya di `flutter_secure_storage` (Keystore/Keychain). Tidak boleh masuk log, analytics, crash report, atau screenshot. Aktifkan `FLAG_SECURE` di Android. |
| **Rahasia di repo** | `key.properties`, `*.jks`, `google-services.json`, `.env` harus di `.gitignore`. Cek riwayat git juga, bukan hanya file saat ini. |
| **Dependensi** | `pubspec.lock` dikunci dan diawasi Dependabot. Setiap paket baru ditinjau karena risiko supply chain. |
| **CI** | Wajib menjalankan `flutter analyze` (nol isu), `flutter test`, dan build rilis dengan penandatanganan di runner aman. |
| **Rilis** | Versi dari tag `v*`, changelog otomatis, artefak AAB/APK yang ditandatangani. |

---

## 4. Persiapan Sebelum Memulai

- Commit semua perubahan dan buat branch baru, misalnya `refactor/struktur`.
- Jalankan agent satu fase per pesan. Mode "Full access" artinya agent bebas mengubah dan menghapus file.
- Jangan pernah menempelkan seed phrase atau private key asli ke chat agent.

---

## 5. Prompt untuk Agent (tempel ke chat Qubexa)

```text
Tugas: tingkatkan repo "KASPA WALLET" (Flutter) ke standar enterprise TANPA
mengubah perilaku aplikasi. Kerjakan BERTAHAP, satu fase per langkah, commit
terpisah per fase (git mv agar history terjaga). Jangan hapus fitur.
Jangan pernah mencetak, menyimpan, atau meng-commit seed phrase, private key,
key.properties, keystore, atau google-services.json.

FASE 0 – Audit (jangan ubah apa pun)
- Laporkan isi lib/, test/, .github/, android/ dan apa yang belum ada
  (SECURITY.md, CONTRIBUTING.md, docs/, scripts/, .env.example,
  integration_test/, CI). Periksa apakah ada rahasia yang ter-track di git
  (key.properties, *.jks, google-services.json, .env) termasuk di riwayat.
  Tunggu persetujuan saya sebelum lanjut.

FASE 1 – Kebersihan repo
- Perbarui .gitignore: .idea/, build/, .dart_tool/, *.iml, *.log, .env,
  key.properties, *.jks, google-services.json. Keluarkan yang sudah terlanjur
  ter-track (git rm --cached).
- Buat .env.example tanpa secret.
- Tambahkan SECURITY.md (cara melapor celah), CONTRIBUTING.md (setup dev:
  versi Flutter, Android Studio, flutter pub get, codegen), CODE_OF_CONDUCT.md.

FASE 2 – Kualitas kode
- Jalankan `flutter analyze`, perbaiki ke nol isu (ganti impor deprecated,
  mis. package:flutter/material.dart sesuai pesan analyzer). Jangan mengubah
  logika. Pastikan `flutter test` hijau.
- Perketat analysis_options.yaml (lint ketat), tanpa menonaktifkan aturan
  hanya untuk menyembunyikan peringatan.

FASE 3 – Struktur lib/
- Susun menjadi app/, core/{crypto,network,storage,error,utils,constants}/,
  features/<fitur>/{data,domain,presentation}/, shared/, l10n/.
- Pindahkan kode per fitur, satu fitur per commit. Setelah tiap commit:
  `flutter analyze && flutter test` harus lolos dan app tetap build.
- Semua kode kunci, mnemonic, dan signing dikumpulkan di core/crypto/ dengan
  antarmuka yang jelas. Seed/private key hanya lewat flutter_secure_storage.
- Pastikan tidak ada log yang memuat data sensitif; aktifkan FLAG_SECURE di
  Android pada layar seed/kunci.

FASE 4 – Test
- Susun test/ mirror struktur lib/. Tambah unit test untuk core/crypto
  (derivasi, signing, validasi alamat) dan fitur send/receive.
- Tambah integration_test/ untuk alur: buat wallet -> terima -> kirim
  (jaringan testnet/mock, bukan dana asli).

FASE 5 – Docs & scripts
- docs/architecture.md (lapisan dan alur data), docs/threat-model.md
  (aset, ancaman, mitigasi), docs/release.md (cara rilis).
- scripts/ untuk build debug/release dan generate kode.
- Perbarui README: fitur, cara menjalankan, struktur folder.

FASE 6 – CI/CD
- .github/workflows/ci.yml: flutter analyze (gagal bila ada isu), flutter test,
  build debug APK, dengan cache dan path filter.
- .github/workflows/release.yml: trigger tag v*, build AAB/APK ditandatangani
  memakai GitHub Secrets, upload artefak, buat GitHub Release dengan changelog.
- .github/dependabot.yml: pub dan github-actions, mingguan.
- Template ISSUE_TEMPLATE dan PULL_REQUEST_TEMPLATE.
- iOS: tambahkan hanya jika saya minta.

SELESAI JIKA: analyze nol isu, semua test hijau, app tetap build dan berjalan,
tidak ada rahasia di repo, CI hijau, dokumentasi lengkap.
```

---

## 6. Perintah Verifikasi Lokal

```bash
flutter analyze
flutter test
flutter build apk --debug
# Rilis (butuh key.properties + google-services.json lokal, jangan di-commit)
flutter build apk --release
flutter build appbundle --release
```
