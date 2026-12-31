#!/bin/bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
FLUTTER="${FLUTTER:-fvm flutter}"
ELECTRON_ZIP="../high-sierra/build/electron/electron-v26.6.10-darwin-x64.zip"

$FLUTTER pub get
case "${1:-mac}" in
  mac)
    $FLUTTER run --release -d macos
    ;;
  electron)
    $FLUTTER build web --release -t lib/main_web.dart \
      --no-web-resources-cdn --no-wasm-dry-run
    if [ ! -d build/electron/Electron.app ]; then
      mkdir -p build/electron
      ditto -x -k "$ELECTRON_ZIP" build/electron
    fi
    build/electron/Electron.app/Contents/MacOS/Electron electron
    ;;
  *)
    echo "Uso: tool/run.sh [mac|electron]"
    exit 1
    ;;
esac
