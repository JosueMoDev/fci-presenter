#!/bin/bash
set -euo pipefail

SPIKE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="26.6.10"
CHECKSUM="faca327a094a9bce54184d4fe6b74b4580e53c8a1fafa94f9a8651f41be3aca7"
NAME="Prueba High Sierra"
ARCHIVE="electron-v$VERSION-darwin-x64.zip"
CACHE="$SPIKE/build/electron"
STAGE="$SPIKE/build/stage"
APP="$STAGE/$NAME.app"
DMG="$SPIKE/build/Prueba-High-Sierra-Intel.dmg"
PLIST="$APP/Contents/Info.plist"

if [ ! -f "$SPIKE/build/web/main.dart.js" ]; then
  echo "Falta la compilación web. Ver README.md"
  exit 1
fi

mkdir -p "$CACHE"
if [ ! -f "$CACHE/$ARCHIVE" ]; then
  curl -fL -o "$CACHE/$ARCHIVE" \
    "https://github.com/electron/electron/releases/download/v$VERSION/$ARCHIVE"
fi
echo "$CHECKSUM  $CACHE/$ARCHIVE" | shasum -a 256 -c -

rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
ditto -x -k "$CACHE/$ARCHIVE" "$STAGE"
mv "$STAGE/Electron.app" "$APP"
mv "$STAGE/LICENSE" "$STAGE/LICENSES.chromium.html" "$APP/Contents/Resources/"
rm -f "$STAGE/version" "$APP/Contents/Resources/default_app.asar"
mv "$APP/Contents/MacOS/Electron" "$APP/Contents/MacOS/$NAME"

plutil -replace CFBundleExecutable -string "$NAME" "$PLIST"
plutil -replace CFBundleName -string "$NAME" "$PLIST"
plutil -replace CFBundleDisplayName -string "$NAME" "$PLIST"
plutil -replace CFBundleIdentifier -string "org.fci.presenter.highsierra.spike" "$PLIST"
plutil -replace CFBundleShortVersionString -string "0.1.0" "$PLIST"
plutil -replace CFBundleVersion -string "1" "$PLIST"

mkdir -p "$APP/Contents/Resources/app"
cp "$SPIKE"/electron/{package.json,main.cjs,preload.cjs,selftest.cjs} "$APP/Contents/Resources/app/"
ditto "$SPIKE/build/web" "$APP/Contents/Resources/web"

xattr -cr "$APP"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"

ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "$NAME" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$DMG"
echo "Listo: $DMG"
