#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/apps/presenter/build/electron"
RUNNER="$BUILD/runner"
export FCI_RESOURCES="$BUILD/stage/FCI Presenter.app/Contents/Resources"
export FCI_RESULTS="$BUILD/check"
export FCI_INCLUDE_BUILT_IN=1

if [ ! -d "$FCI_RESOURCES" ]; then
  echo "Primero ejecuta tool/build_high_sierra.sh"
  exit 1
fi
if [ ! -d "$RUNNER/Electron.app" ]; then
  mkdir -p "$RUNNER"
  ditto -x -k "$BUILD/downloads/electron-v26.6.10-darwin-x64.zip" "$RUNNER"
fi

FCI_DATA_FOLDER="$(mktemp -d "${TMPDIR:-/tmp}/fci-check.XXXXXX")"
export FCI_DATA_FOLDER
export FCI_HOME="$FCI_DATA_FOLDER"
trap 'rm -rf "$FCI_DATA_FOLDER"' EXIT
mkdir -p "$FCI_RESULTS" "$FCI_HOME/dev"

"$RUNNER/Electron.app/Contents/MacOS/Electron" \
  "$ROOT/apps/presenter/electron/test/app_check.cjs" 2>&1 | tee "$FCI_RESULTS/log.txt"
