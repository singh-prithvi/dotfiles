#!/usr/bin/env bash
# scripts/backup.sh — Timestamped backup of documents and dotfiles
#
# Usage: backup.sh [destination]
#   Default destination: ~/backup/

set -euo pipefail

TIMESTAMP=$(date +%Y%m%d-%H%M%S)
DEST="${1:-$HOME/backup}/$TIMESTAMP"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; RESET='\033[0m'

info() { echo -e "${GREEN}[→]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
die()  { echo -e "${RED}[✗]${RESET} $*"; exit 1; }

# ─── Prerequisite checks ──────────────────────────────────────────────────────
command -v rsync &>/dev/null || die "rsync is required but not installed"

mkdir -p "$DEST" || die "Cannot create backup directory: $DEST"

echo
info "Backup started: $(date)"
info "Destination:    $DEST"
echo

# ─── Backup targets ───────────────────────────────────────────────────────────
backup_dir() {
    local src="$1" label="$2"
    if [[ -d "$src" ]]; then
        info "Backing up $label..."
        rsync -ah --info=progress2 "$src" "$DEST/" || warn "rsync failed for $label"
    else
        warn "Skipping $label — not found: $src"
    fi
}

backup_dir "$HOME/Documents"  "Documents"
backup_dir "$HOME/.dotfiles"  "dotfiles"

# ─── Summary ──────────────────────────────────────────────────────────────────
echo
BACKUP_SIZE=$(du -sh "$DEST" 2>/dev/null | cut -f1)
info "Backup complete: $BACKUP_SIZE written to $DEST"

# Keep only last 10 backups — clean up older ones
BACKUP_ROOT="${1:-$HOME/backup}"
BACKUP_COUNT=$(find "$BACKUP_ROOT" -maxdepth 1 -type d | wc -l)
if [[ $BACKUP_COUNT -gt 11 ]]; then  # 11 = 10 backups + parent dir
    info "Cleaning old backups (keeping last 10)..."
    # Sort by name (which is timestamp), delete all but last 10
    find "$BACKUP_ROOT" -maxdepth 1 -type d ! -path "$BACKUP_ROOT" | \
        sort | head -n -10 | xargs rm -rf
fi
