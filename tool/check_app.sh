#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/flutter_env.sh"
CYCLES="${1:-3}"
if ! [[ "$CYCLES" =~ ^[1-9][0-9]*$ ]]; then
  echo "Uso: tool/check_app.sh [ciclos]"
  exit 1
fi
LOG="$(mktemp "${TMPDIR:-/tmp}/fci-app.XXXXXX")"
trap 'rm -f "$LOG"' EXIT

cd "$ROOT/apps/presenter"
"$FLUTTER" run --profile -d macos -t integration_test/app_check.dart \
  --dart-define="CYCLES=$CYCLES" 2>&1 | tee "$LOG" || true
grep -q 'RESULTADO: OK' "$LOG"
