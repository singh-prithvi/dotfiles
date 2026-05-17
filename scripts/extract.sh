#!/usr/bin/env bash
# scripts/extract.sh — Universal archive extractor
#
# Usage: extract.sh <archive>
# Note: The extract() shell function in functions.sh is faster (no fork).
#       This script exists for use from file managers or non-bash contexts.

set -euo pipefail

[[ -z "${1:-}" ]] && { echo "Usage: extract.sh <archive>"; exit 1; }
[[ ! -f "$1" ]]  && { echo "Error: '$1' is not a file"; exit 1; }

case "$1" in
    *.tar.*)    tar -xf "$1"    ;;   # GNU tar auto-detects: .gz .bz2 .xz .zst
    *.zip)      unzip "$1"      ;;
    *.7z)       7z x "$1"       ;;
    *.rar)      unrar x "$1"    ;;
    *.gz)       gunzip "$1"     ;;
    *.bz2)      bunzip2 "$1"    ;;
    *.xz)       unxz "$1"       ;;
    *.zst)      zstd -d "$1"    ;;
    *)
        echo "Unsupported format: '$1'"
        echo "Supported: .tar.* .zip .7z .rar .gz .bz2 .xz .zst"
        exit 1
        ;;
esac

echo "Extracted: $1"
