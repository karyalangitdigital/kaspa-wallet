#!/usr/bin/env bash
# Run code generation (freezed, json_serializable, riverpod_generator)
# Usage: ./scripts/codegen.sh

set -euo pipefail

echo "🔄 Running code generation..."

flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

echo "✅ Code generation complete"