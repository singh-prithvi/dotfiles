#!/usr/bin/env bash
# scripts/cpp-run.sh — Compile and run a single C++ file
#
# Usage: cpp-run.sh <file.cpp> [-- args...]
#   cpp-run.sh main.cpp
#   cpp-run.sh main.cpp -- input.txt

set -euo pipefail

[[ -z "${1:-}" ]] && { echo "Usage: cpp-run.sh <file.cpp> [-- args...]"; exit 1; }

FILE="$1"; shift
[[ -f "$FILE" ]] || { echo "Error: '$FILE' not found"; exit 1; }

# $$ = PID ensures no collision if run in multiple terminals simultaneously
OUT="/tmp/cpp-run-$$"

# Trap cleans up on exit, error, or Ctrl-C
trap 'rm -f "$OUT"' EXIT

g++ "$FILE" \
    -std=c++20 \
    -Wall \
    -Wextra \
    -Og \
    -o "$OUT"

"$OUT" "$@"
