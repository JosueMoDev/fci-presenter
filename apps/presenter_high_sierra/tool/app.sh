#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

NAME="FCI Presenter High Sierra"
FLUTTER="$HERE/../presenter"
export CONFIGURATION="${CONFIGURATION:-release}"
OUT="$BUILD/$CONFIGURATION"
APP="$OUT/$NAME.app"

"$HERE/tool/build.sh"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/bibles" "$APP/Contents/Resources/sounds"
cp "$OUT/App" "$APP/Contents/MacOS/$NAME"
cp "$FLUTTER"/assets/bibles/*.json "$APP/Contents/Resources/bibles/"
cp "$FLUTTER/assets/sounds/buzzer.wav" "$APP/Contents/Resources/sounds/"

TOOLCHAIN="$DEVELOPER/Toolchains/XcodeDefault.xctoolchain/usr"
"$TOOLCHAIN/bin/swift-stdlib-tool" --copy --platform macosx --scan-executable "$APP/Contents/MacOS/$NAME" \
  --source-libraries "$TOOLCHAIN/lib/swift-5.0/macosx" --destination "$APP/Contents/Frameworks"

python3 -I "$HERE/tool/icns.py" "$FLUTTER/macos/Runner/Assets.xcassets/AppIcon.appiconset" "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>es</string>
  <key>CFBundleExecutable</key><string>$NAME</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleIdentifier</key><string>org.fraternidadcristiana.presenter.highsierra</string>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>10.13</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST
plutil -lint "$APP/Contents/Info.plist" > /dev/null
for library in "$APP/Contents/Frameworks"/*.dylib; do codesign --force --sign - "$library"; done
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
echo "OK    $APP"
