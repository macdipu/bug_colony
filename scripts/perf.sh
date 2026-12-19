#!/usr/bin/env bash
# Sandbox frame rate and draw calls per ant preset (M7.1, M7.2), profile
# mode. Usage: bash scripts/perf.sh [device id]   (default emulator-5554)
set -euo pipefail
cd "$(dirname "$0")/.."
dev="${1:-emulator-5554}"
flutter drive --profile -d "$dev" \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/perf_test.dart \
  --dart-define-from-file=config/dev.json 2>&1 | grep -E 'PERF|All tests|failed|Exception'
