#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

MODULES=(Core Infrastructure Display Presenter)
CONFIGURATION="${CONFIGURATION:-debug}"
OUT="$BUILD/$CONFIGURATION"
mkdir -p "$OUT/modules" "$CLANG_MODULE_CACHE_PATH"

flags=(-sdk "$SDK" -target "$TARGET" -swift-version 5 -warnings-as-errors
  -module-cache-path "$CLANG_MODULE_CACHE_PATH" -I "$OUT/modules" -L "$OUT")
if [ "$CONFIGURATION" = release ]; then
  flags+=(-O -whole-module-optimization)
else
  flags+=(-Onone -g -enable-testing)
fi

compile_module() {
  local name="$1"
  local sources=()
  while IFS= read -r file; do sources+=("$file"); done \
    < <(find "$HERE/Sources/$name" -name '*.swift' | sort)
  [ ${#sources[@]} -eq 0 ] && return 0
  "$SWIFTC" "${flags[@]}" -parse-as-library -module-name "$name" \
    -emit-module -emit-module-path "$OUT/modules/$name.swiftmodule" \
    -emit-library -static -o "$OUT/lib$name.a" "${sources[@]}"
  echo "OK    $name"
}

compile_app() {
  local sources=()
  while IFS= read -r file; do sources+=("$file"); done \
    < <(find "$HERE/Sources/App" -name '*.swift' | sort)
  "$SWIFTC" "${flags[@]}" -module-name App -emit-executable -o "$OUT/App" "${sources[@]}" \
    -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
    -lCore -lInfrastructure -lDisplay -lPresenter -lsqlite3 \
    -framework AppKit -framework PDFKit -framework AVFoundation -framework QuartzCore
  echo "OK    App"
}

only="${1:-}"
for module in "${MODULES[@]}"; do
  if [ -z "$only" ] || [ "$only" = "$module" ]; then compile_module "$module"; fi
  [ "$only" = "$module" ] && exit 0
done
if [ -z "$only" ] || [ "$only" = App ]; then compile_app; fi
