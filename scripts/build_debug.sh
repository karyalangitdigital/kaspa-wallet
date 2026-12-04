#!/usr/bin/env bash
# Build debug APK
# Usage: ./scripts/build_debug.sh

set -euo pipefail

echo "🔧 Building debug APK..."

flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter build apk --debug

echo "✅ Debug APK: build/app/outputs/flutter-apk/app-debug.apk"