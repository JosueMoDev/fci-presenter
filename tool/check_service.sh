#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/flutter_env.sh"
LOG="$(mktemp "${TMPDIR:-/tmp}/fci-service.XXXXXX")"
trap 'rm -f "$LOG"' EXIT

cd "$ROOT/apps/presenter"
"$FLUTTER" run --profile -d macos -t integration_test/service_check.dart 2>&1 | tee "$LOG" || true
grep -q 'RESULTADO: OK' "$LOG"
