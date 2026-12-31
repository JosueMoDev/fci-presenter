#!/bin/bash
set -euo pipefail

SPIKE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAME="Prueba High Sierra"
export SPIKE_SELFTEST="$SPIKE/build/selftest"

mkdir -p "$SPIKE_SELFTEST"
"$SPIKE/build/stage/$NAME.app/Contents/MacOS/$NAME" 2>&1 | tee "$SPIKE_SELFTEST/log.txt"
