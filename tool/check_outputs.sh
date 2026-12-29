#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/flutter_env.sh"
LOG="$(mktemp "${TMPDIR:-/tmp}/fci-outputs.XXXXXX")"
trap 'rm -f "$LOG"' EXIT

cd "$ROOT/apps/presenter"
"$FLUTTER" run -d macos -t integration_test/real_outputs_check.dart 2>&1 | tee "$LOG" || true
grep -q 'RESULTADO: OK' "$LOG"
