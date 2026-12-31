#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/flutter_env.sh"

NAME="FCI Presenter"
PRESENTER="$ROOT/apps/presenter"
BUILD="$PRESENTER/build/electron"
DOWNLOADS="$BUILD/downloads"
STAGE="$BUILD/stage"
APP="$STAGE/$NAME.app"
RESOURCES="$APP/Contents/Resources"
PLIST="$APP/Contents/Info.plist"
DMG="$BUILD/FCI-Presenter-High-Sierra-Intel.dmg"

ELECTRON="electron-v26.6.10-darwin-x64.zip"
ELECTRON_URL="https://github.com/electron/electron/releases/download/v26.6.10/$ELECTRON"
ELECTRON_SUM="faca327a094a9bce54184d4fe6b74b4580e53c8a1fafa94f9a8651f41be3aca7"
SQLITE="better-sqlite3-v11.10.0-electron-v116-darwin-x64.tar.gz"
SQLITE_URL="https://github.com/WiseLibs/better-sqlite3/releases/download/v11.10.0/$SQLITE"
SQLITE_SUM="c9801982ba27642429bd7af75e34a8808ff5bbdcea560ec37c3338867d5934d8"

download() {
  local file="$DOWNLOADS/$1"
  if [ ! -f "$file" ]; then
    curl -fL -o "$file.part" "$2"
    mv "$file.part" "$file"
  fi
  echo "$3  $file" | shasum -a 256 -c -
}

mkdir -p "$DOWNLOADS"
download "$ELECTRON" "$ELECTRON_URL" "$ELECTRON_SUM"
download "$SQLITE" "$SQLITE_URL" "$SQLITE_SUM"

cd "$PRESENTER"
"$FLUTTER" build web --release -t lib/main_electron.dart -o "$BUILD/web" \
  --no-web-resources-cdn --no-wasm-dry-run

rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
ditto -x -k "$DOWNLOADS/$ELECTRON" "$STAGE"
mv "$STAGE/Electron.app" "$APP"
mv "$STAGE/LICENSE" "$STAGE/LICENSES.chromium.html" "$RESOURCES/"
rm -f "$STAGE/version" "$RESOURCES/default_app.asar"
mv "$APP/Contents/MacOS/Electron" "$APP/Contents/MacOS/$NAME"

VERSION="$(sed -nE 's/^version: *([0-9.]+).*/\1/p' pubspec.yaml)"
for entry in \
  "CFBundleExecutable=$NAME" \
  "CFBundleName=$NAME" \
  "CFBundleDisplayName=$NAME" \
  "CFBundleIdentifier=org.fraternidadcristiana.presenter.highsierra" \
  "CFBundleShortVersionString=$VERSION" \
  "CFBundleVersion=$VERSION"; do
  plutil -replace "${entry%%=*}" -string "${entry#*=}" "$PLIST"
done

ELECTRON_RUN_AS_NODE=1 "$APP/Contents/MacOS/$NAME" "$ROOT/tool/make_icns.cjs" \
  macos/Runner/Assets.xcassets/AppIcon.appiconset "$RESOURCES/electron.icns"

mkdir -p "$RESOURCES/app"
cp electron/*.cjs electron/package.json "$RESOURCES/app/"
ditto "$BUILD/web" "$RESOURCES/web"
tar -xzf "$DOWNLOADS/$SQLITE" -C "$BUILD" build/Release/better_sqlite3.node
cp "$BUILD/build/Release/better_sqlite3.node" "$RESOURCES/"

ELECTRON_RUN_AS_NODE=1 FCI_SQLITE="$RESOURCES/better_sqlite3.node" \
  "$APP/Contents/MacOS/$NAME" --test electron/test/*.test.cjs

xattr -cr "$APP"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"

ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "$NAME" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$DMG"
echo "Listo: $DMG"
