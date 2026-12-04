#!/usr/bin/env bash
# Download the puzzle input for a given day into inputs/dayNN.txt.
# Usage: scripts/pull.sh [day] [year]
#
# Reads the session cookie from $AOC_SESSION, then .aoc-session, then
# ~/.config/aoc/session.  The cookie is the raw value of the `session`
# cookie on adventofcode.com (open DevTools -> Application -> Cookies).

set -euo pipefail

cd "$(dirname "$0")/.."

day="${1:-$(date +%-d)}"
year="${2:-${AOC_YEAR:-2026}}"
day_padded=$(printf '%02d' "$day")

session="${AOC_SESSION:-}"
if [ -z "$session" ] && [ -f .aoc-session ]; then
  session="$(tr -d ' \t\r\n' < .aoc-session)"
fi
if [ -z "$session" ] && [ -f "$HOME/.config/aoc/session" ]; then
  session="$(tr -d ' \t\r\n' < "$HOME/.config/aoc/session")"
fi
if [ -z "$session" ]; then
  echo "error: no session cookie found." >&2
  echo "       set \$AOC_SESSION, or write it to .aoc-session or ~/.config/aoc/session" >&2
  exit 1
fi

out="inputs/day${day_padded}.txt"
mkdir -p inputs

if [ -s "$out" ]; then
  echo "input already present at $out (size=$(wc -c < "$out")), skipping download"
  exit 0
fi

url="https://adventofcode.com/${year}/day/${day}/input"
echo "pulling ${year} day ${day} from ${url}"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

http_status=$(curl -sS \
  -o "$tmp" \
  -w '%{http_code}' \
  -H "Cookie: session=${session}" \
  -A "github.com/JonnyWalker81/aoc-2026 by jonnyrpi@gmail.com" \
  "$url")

if [ "$http_status" != "200" ]; then
  echo "error: HTTP $http_status from adventofcode.com" >&2
  echo "---response---" >&2
  cat "$tmp" >&2 || true
  exit 1
fi

mv "$tmp" "$out"
trap - EXIT

lines=$(wc -l < "$out" | tr -d ' ')
bytes=$(wc -c < "$out" | tr -d ' ')
echo "saved $out (${lines} lines, ${bytes} bytes)"
