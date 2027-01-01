#!/bin/bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
FLUTTER="${FLUTTER:-fvm flutter}"
ELECTRON_ZIP="../high-sierra/build/electron/electron-v26.6.10-darwin-x64.zip"
ELECTRON="build/electron/Electron.app"
SAMPLES="$PWD/muestras"
mkdir -p build

if [ ! -f "$SAMPLES/6-danado.mp4" ]; then
  echo "Creando los videos de muestra..."
  xcrun swift tool/make_samples.swift "$SAMPLES"
fi

$FLUTTER pub get

build_web() {
  $FLUTTER build web --release -t lib/main_web.dart \
    --no-web-resources-cdn --no-wasm-dry-run
  if [ ! -d "$ELECTRON" ]; then
    mkdir -p build/electron
    ditto -x -k "$ELECTRON_ZIP" build/electron
  fi
}

case "${1:-mac}" in
  mac)
    $FLUTTER run --release -d macos --dart-define="MUESTRAS=$SAMPLES" 2>&1 \
      | tee build/resultado-mac.txt
    ;;
  electron)
    build_web
    "$ELECTRON/Contents/MacOS/Electron" electron 2>&1 \
      | tee build/resultado-electron.txt
    ;;
  imac)
    build_web
    STAGE="build/imac"
    APP="$STAGE/Prueba de video.app"
    rm -rf "$STAGE"
    mkdir -p "$STAGE"
    ditto "$ELECTRON" "$APP"
    mv "$APP/Contents/MacOS/Electron" "$APP/Contents/MacOS/Prueba de video"
    plutil -replace CFBundleExecutable -string "Prueba de video" "$APP/Contents/Info.plist"
    plutil -replace CFBundleName -string "Prueba de video" "$APP/Contents/Info.plist"
    plutil -replace CFBundleIdentifier \
      -string "org.fraternidadcristiana.videoSpike" "$APP/Contents/Info.plist"
    rm -f "$APP/Contents/Resources/default_app.asar"
    ditto electron "$APP/Contents/Resources/app"
    ditto build/web "$APP/Contents/Resources/web"
    ditto "$SAMPLES" "$APP/Contents/Resources/muestras"
    xattr -cr "$APP"
    codesign --force --deep --sign - "$APP"
    codesign --verify --deep --strict "$APP"
    ln -s /Applications "$STAGE/Applications"
    rm -f build/prueba-de-video.zip build/prueba-de-video.dmg
    hdiutil create -volname "Prueba de video" -srcfolder "$STAGE" \
      -fs HFS+ -format UDZO build/prueba-de-video.dmg
    echo "Listo: $PWD/build/prueba-de-video.dmg"
    ;;
  *)
    echo "Uso: tool/run.sh [mac|electron|imac]"
    exit 1
    ;;
esac
