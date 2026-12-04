#!/usr/bin/env bash
# Run a day's solution.  Defaults to release.
# Usage: scripts/run.sh [day] [--debug] [-- extra cargo args]

set -euo pipefail

cd "$(dirname "$0")/.."

day="${1:-$(date +%-d)}"
shift || true
day_padded=$(printf '%02d' "$day")
bin="day${day_padded}"

mode=(--release)
if [ "${1:-}" = "--debug" ]; then
  mode=()
  shift
fi

exec cargo run "${mode[@]}" --quiet --bin "$bin" "$@"
