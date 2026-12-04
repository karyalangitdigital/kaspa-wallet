#!/usr/bin/env bash
# Build release APK and AAB (requires key.properties + google-services.json)
# Usage: ./scripts/build_release.sh

set -euo pipefail

echo "🔐 Building release artifacts..."

# Check for required files
if [[ ! -f "android/key.properties" ]]; then
  echo "❌ Missing android/key.properties"
  echo "   Copy from android/key.properties.example and fill in values"
  exit 1
fi

if [[ ! -f "android/app/upload-keystore.jks" ]]; then
  echo "❌ Missing android/app/upload-keystore.jks"
  exit 1
fi

flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

echo "📦 Building APK..."
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols

echo "📦 Building AAB..."
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols

echo ""
echo "✅ Release artifacts:"
echo "   APK:  build/app/outputs/flutter-apk/app-release.apk"
echo "   AAB:  build/app/outputs/bundle/release/app-release.aab"
echo "   Symbols: build/app/outputs/symbols/ (upload to Play Console for crash symbolication)"