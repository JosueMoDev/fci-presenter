#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/flutter_env.sh"

cd "$ROOT/apps/presenter"
"$FLUTTER" run -d macos -t integration_test/sample_songs.dart
