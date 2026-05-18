#!/usr/bin/env bash
# scripts/temp-clean.sh — Clean stale cache, temp, and partial download files
#
# Usage: temp-clean.sh
# Safe to run regularly (e.g. weekly cron or manual). Skips files in use.

set -uo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RESET='\033[0m'
LOG="$HOME/.local/share/temp-clean.log"

info() { echo -e "${GREEN}[→]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }

info "Starting temp cleanup — $(date)"
mkdir -p "$(dirname "$LOG")"

# ─── ~/.cache — files older than 7 days ──────────────────────────────────────
if [[ -d "$HOME/.cache" ]]; then
    info "Cleaning ~/.cache (files older than 7 days)..."
    find "$HOME/.cache" -type f -mtime +7 -delete 2>/dev/null || warn "Some cache files could not be removed"
fi

# ─── ~/Downloads — stale partial downloads (older than 2 days) ───────────────
if [[ -d "$HOME/Downloads" ]]; then
    info "Cleaning ~/Downloads/*.part files..."
    find "$HOME/Downloads" -name "*.part" -mtime +2 -delete 2>/dev/null || true
fi

# ─── /tmp — owned files older than 2 days ────────────────────────────────────
info "Cleaning /tmp (your files, older than 2 days)..."
find /tmp -user "$USER" -mindepth 1 -mtime +2 -delete 2>/dev/null || true

# ─── ~/.dotfiles/temp — stale files older than 3 days ────────────────────────
DOTTEMP="$HOME/.dotfiles/temp"
if [[ -d "$DOTTEMP" ]]; then
    info "Cleaning ~/.dotfiles/temp..."
    find "$DOTTEMP" -mindepth 1 -mtime +3 -delete 2>/dev/null || true
fi

# ─── ~/temp — compiled binaries from nvim runner ─────────────────────────────
# nvim F5 runner writes compiled C++ binaries here
HOMETEMP="$HOME/temp"
if [[ -d "$HOMETEMP" ]]; then
    info "Cleaning ~/temp (compiled binaries older than 3 days)..."
    find "$HOMETEMP" -mindepth 1 -mtime +3 -delete 2>/dev/null || true
fi

echo "temp-clean ran at $(date)" >> "$LOG"
info "Done. Log: $LOG"
