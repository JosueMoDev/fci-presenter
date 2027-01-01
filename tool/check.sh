#!/bin/bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/flutter_env.sh"
OUT="$(mktemp -d "${TMPDIR:-/tmp}/fci-check.XXXXXX")" || exit 1
trap 'rm -rf "$OUT"' EXIT

run_tests() {
  if [ "$1" = core ] || [ "$1" = infrastructure ]; then
    "$DART" test --test-randomize-ordering-seed=random --coverage-path="$OUT/$1.info"
  else
    "$FLUTTER" test --no-pub --test-randomize-ordering-seed=random \
      --coverage --coverage-path="$OUT/$1.info"
  fi
}

step() {
  local name="$1"
  shift
  if "$@" > "$OUT/$name.log" 2>&1; then
    echo "OK    $name"
  else
    echo "FALLO $name"
    touch "$OUT/failed"
    grep -vE '^[0-9:]+ \+[0-9]+(:| -[0-9]+: [^[]*$)' "$OUT/$name.log" | tail -40
  fi
}

coverage() {
  awk -F'[:,]' -v name="$1" '
    /^SF:/ { counted = $0 !~ /\.(freezed|g)\.dart/ }
    /^DA:/ && counted { total++; if ($3 > 0) hit++ }
    END { if (total) printf "%-15s %5.1f %%  (%d de %d líneas)\n", name, 100 * hit / total, hit, total }
  ' "$OUT/$1.info"
}

packages=(core:packages/core infrastructure:packages/infrastructure display:packages/display presenter:apps/presenter)

for package in "${packages[@]:2}"; do
  cd "$ROOT/${package#*:}" && "$FLUTTER" pub get --offline > /dev/null 2>&1 \
    || "$FLUTTER" pub get > /dev/null || exit 1
done

for package in "${packages[@]}"; do
  name="${package%%:*}"
  cd "$ROOT/${package#*:}" || exit 1
  step "$name-formato" "$DART" format --output=none --set-exit-if-changed . &
  step "$name-análisis" "$DART" analyze --fatal-infos . &
done
wait

for package in "${packages[@]}"; do
  cd "$ROOT/${package#*:}" || exit 1
  step "${package%%:*}-tests" run_tests "${package%%:*}"
done

echo
echo "Cobertura"
for package in "${packages[@]}"; do
  [ -f "$OUT/${package%%:*}.info" ] && coverage "${package%%:*}"
done

[ -d "$OUT" ] && [ ! -e "$OUT/failed" ]
