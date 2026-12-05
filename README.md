# aoc-2026

Advent of Code 2026 in Rust. Each day lives in `src/bin/dayNN.rs` and reads
its puzzle input from `inputs/dayNN.txt`.

## Setup

Dev tools come from the flake (rustc, cargo, rust-analyzer, cargo-watch,
cargo-nextest, just, jq, curl):

```sh
direnv allow     # first time only; loads the flake shell on `cd`
```

Put your adventofcode.com `session` cookie somewhere the scripts can find it:

- `$AOC_SESSION` in the environment, **or**
- `./.aoc-session` (gitignored), **or**
- `~/.config/aoc/session`

## Daily workflow

From a shell:

```sh
./scripts/new-day.sh 3       # scaffold day 3 + pull input
./scripts/pull.sh 3          # (re)pull day 3 input only
./scripts/run.sh 3           # cargo run --release --bin day03
./scripts/run.sh 3 --debug   # debug profile
```

Day defaults to today's date-of-month if omitted.

## Neovim commands

The project ships a `.nvim.lua`. To activate it:

1. Rebuild nvim so `exrc = true` is on: `cd ~/nixos-config && dh`.
2. Inside nvim in the project root: `:edit .nvim.lua` then `:trust` (one time).
   (The `:trust` command in this nvim build only operates on the current
   buffer — passing a path gives `E475: Invalid argument`.)

For a session without rebuilding, skip the above and just run
`:source .nvim.lua` once per nvim session.

Commands registered:

| Command          | Purpose                                              |
| ---------------- | ---------------------------------------------------- |
| `:AocNew [day]`  | Scaffold `src/bin/dayNN.rs` from template + pull     |
| `:AocPull [day]` | Download puzzle input only                           |
| `:AocRun [day]`  | Build + run the day (release). Output in a terminal. |
| `:AocOpen [day]` | Edit `src/bin/dayNN.rs`, scaffolding if missing      |

Leader maps (normal mode, in this project; `d` for day — `<leader>a`
is reserved by avante):

- `<leader>dn` — new day (today)
- `<leader>dp` — pull input (today)
- `<leader>dr` — run current day
- `<leader>do` — open current day
- `<leader>dq` — close the output window

`[day]` is optional. When omitted, the commands pick the day from the buffer
name (`day03.rs` → 3) or fall back to today's date.
