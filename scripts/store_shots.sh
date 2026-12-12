#!/usr/bin/env bash
# Captures the Play Store screenshots from an emulator or device into
# docs/store/screenshots/ by running integration_test/store_shots_test.dart
# and taking a screenshot at each `SHOT <name>` line.
# Usage: bash scripts/store_shots.sh [device id]   (default emulator-5554)
set -euo pipefail
cd "$(dirname "$0")/.."
dev="${1:-emulator-5554}"
out=docs/store/screenshots
mkdir -p "$out"
log="$(mktemp)"
flutter test integration_test/store_shots_test.dart -d "$dev" \
  --dart-define-from-file=config/dev.json > "$log" 2>&1 &
pid=$!
seen=""
while kill -0 "$pid" 2>/dev/null; do
  for name in $(grep -o 'SHOT [0-9a-z_]*' "$log" | cut -d' ' -f2); do
    case " $seen " in *" $name "*) continue ;; esac
    seen="$seen $name"
    sleep 2
    MSYS_NO_PATHCONV=1 adb -s "$dev" exec-out screencap -p > "$out/$name.png"
    echo "captured $name"
  done
  sleep 1
done
wait "$pid" || { tail -20 "$log"; exit 1; }
echo "done: $out"
