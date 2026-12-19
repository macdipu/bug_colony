#!/usr/bin/env bash
# Regenerates every generated asset. Deterministic: same code -> same files.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -d tool/asset_gen ] && find tool/asset_gen -name '*_test.dart' | grep -q .; then
  echo "== images (dart:ui via flutter test) =="
  flutter test tool/asset_gen
fi
if [ -f tool/sfx_gen/sfx_gen.dart ]; then
  echo "== sounds =="
  bash scripts/dart.sh run tool/sfx_gen/sfx_gen.dart
fi
if [ -f tool/level_gen/level_gen.dart ]; then
  echo "== level packs =="
  bash scripts/dart.sh run tool/level_gen/level_gen.dart
fi
if [ -f tool/models/build_all.py ]; then
  echo "== 3D models (headless Blender, ADR-0003) =="
  blender="${BLENDER:-}"
  if [ -z "$blender" ]; then
    for c in blender "/c/Program Files/Blender Foundation/Blender $(cut -d. -f1,2 tool/models/BLENDER_VERSION)/blender.exe"       "/Applications/Blender.app/Contents/MacOS/Blender"; do
      if command -v "$c" >/dev/null 2>&1 || [ -x "$c" ]; then blender="$c"; break; fi
    done
  fi
  [ -n "$blender" ] || { echo "Blender $(cat tool/models/BLENDER_VERSION) not found; set BLENDER=/path/to/blender" >&2; exit 1; }
  log="$(mktemp)"
  status=0
  "$blender" --background --factory-startup --python tool/models/test_kit.py >"$log" 2>&1 || status=$?
  [ "$status" -eq 0 ] || { cat "$log"; rm -f "$log"; echo "model kit tests failed" >&2; exit "$status"; }
  "$blender" --background --factory-startup --python tool/models/build_all.py -- --out assets/models >"$log" 2>&1 || status=$?
  grep -F '[models]' "$log" || cat "$log"
  rm -f "$log"
  [ "$status" -eq 0 ] || { echo "model build failed" >&2; exit "$status"; }
fi
echo "Assets generated."
