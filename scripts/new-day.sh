#!/usr/bin/env bash
# Scaffold a new day: create src/bin/dayNN.rs from the template and pull input.
# Usage: scripts/new-day.sh [day] [year]

set -euo pipefail

cd "$(dirname "$0")/.."

day="${1:-$(date +%-d)}"
year="${2:-${AOC_YEAR:-2026}}"
day_padded=$(printf '%02d' "$day")

src="src/bin/day${day_padded}.rs"
if [ -e "$src" ]; then
  echo "note: $src already exists, leaving it alone"
else
  mkdir -p src/bin
  sed "s/__DAY__/${day}/g" templates/day.rs > "$src"
  echo "created $src"
fi

./scripts/pull.sh "$day" "$year" || {
  echo "warn: input pull failed; create inputs/day${day_padded}.txt manually" >&2
}
