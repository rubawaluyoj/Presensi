#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ -f android/app/build.gradle.kts && -f android/app/src/main/AndroidManifest.xml ]]; then
  echo "Android scaffold already exists."
  exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

flutter create \
  --platforms=android \
  --org=id.uad \
  --project-name=tendikmodern \
  "$TMP_DIR/tendikmodern"

cp -R "$TMP_DIR/tendikmodern/android" "$ROOT/android"
python3 "$ROOT/scripts/patch_android.py"
echo "Android scaffold generated and configured."
