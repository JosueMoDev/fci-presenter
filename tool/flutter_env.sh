ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -nE 's/.*"flutter": *"([^"]+)".*/\1/p' "$ROOT/.fvmrc")"
FLUTTER_BIN="${FLUTTER_BIN:-$HOME/fvm/versions/$VERSION/bin}"
FLUTTER="$FLUTTER_BIN/flutter"
DART="$FLUTTER_BIN/cache/dart-sdk/bin/dart"

if [ ! -x "$FLUTTER" ]; then
  echo "No se encontró Flutter $VERSION en $FLUTTER_BIN"
  exit 1
fi
