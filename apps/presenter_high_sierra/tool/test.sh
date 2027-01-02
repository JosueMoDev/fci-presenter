#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

CHOSEN_CONFIGURATION="${CONFIGURATION:-}"
TEST_TARGET="x86_64-apple-macosx13.0"
XCTEST_FRAMEWORKS="$PLATFORM/Library/Frameworks"
XCTEST_LIBRARIES="$PLATFORM/usr/lib"

configuration_for() {
  if [ -n "$CHOSEN_CONFIGURATION" ]; then echo "$CHOSEN_CONFIGURATION"; return; fi
  case "$1" in
    CoreTests | InfrastructureTests) echo release ;;
    *) echo debug ;;
  esac
}

BUILT=""
build_libraries() {
  case " $BUILT " in *" $1 "*) return ;; esac
  for library in Core Infrastructure Display Presenter; do
    CONFIGURATION="$1" "$HERE/tool/build.sh" "$library" > /dev/null
  done
  BUILT="$BUILT $1"
}

run_tests() {
  local name="$1"
  local filter="${2:-}"
  local configuration
  configuration="$(configuration_for "$name")"
  build_libraries "$configuration"
  local OUT="$BUILD/$configuration"
  local sources=()
  while IFS= read -r file; do sources+=("$file"); done \
    < <(find "$HERE/Tests/$name" "$HERE/Tests/Support" -name '*.swift' | sort)
  [ ${#sources[@]} -eq 0 ] && return 0
  local bundle="$OUT/$name.xctest"
  mkdir -p "$bundle/Contents/MacOS"
  "$SWIFTC" -sdk "$SDK" -target "$TEST_TARGET" -swift-version 5 -warnings-as-errors -Onone -g \
    -module-cache-path "$CLANG_MODULE_CACHE_PATH" -I "$OUT/modules" -L "$OUT" \
    -F "$XCTEST_FRAMEWORKS" -I "$XCTEST_LIBRARIES" -L "$XCTEST_LIBRARIES" \
    -module-name "$name" -parse-as-library -Xlinker -bundle -o "$bundle/Contents/MacOS/$name" "${sources[@]}" \
    -Xlinker -rpath -Xlinker "$XCTEST_FRAMEWORKS" -Xlinker -rpath -Xlinker "$XCTEST_LIBRARIES" \
    -Xlinker -rpath -Xlinker /usr/lib/swift \
    -lPresenter -lDisplay -lInfrastructure -lCore -lsqlite3 \
    -framework XCTest -framework AppKit -framework PDFKit -framework AVFoundation -framework QuartzCore
  cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>$name</string>
  <key>CFBundleIdentifier</key><string>org.fraternidadcristiana.presenter.highsierra.$name</string>
  <key>CFBundlePackageType</key><string>BNDL</string>
</dict></plist>
PLIST
  if [ -n "$filter" ]; then
    arch -x86_64 "$DEVELOPER/usr/bin/xctest" -XCTest "$filter" "$bundle"
  else
    arch -x86_64 "$DEVELOPER/usr/bin/xctest" "$bundle"
  fi
}

module="${1:-}"
filter="${2:-}"
if [ -n "$module" ]; then
  run_tests "$module" "$filter"
else
  for name in CoreTests InfrastructureTests DisplayTests PresenterTests AppTests; do
    [ -d "$HERE/Tests/$name" ] && run_tests "$name"
  done
fi
