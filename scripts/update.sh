#!/usr/bin/env bash
# scripts/update.sh — Pull latest dotfiles and re-apply
#
# Usage: update.sh [--packages]
#   --packages  Also update system packages (slower)

set -euo pipefail

DOTFILES="$HOME/.dotfiles"
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; RESET='\033[0m'

info() { echo -e "${GREEN}[→]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
err()  { echo -e "${RED}[✗]${RESET} $*"; }

cd "$DOTFILES"

# ─── Check for uncommitted changes ────────────────────────────────────────────
if [[ -n "$(git status --porcelain)" ]]; then
    warn "You have uncommitted changes:"
    git status --short
    read -rp "Stash and continue? [y/N] " reply
    if [[ "$reply" =~ ^[Yy]$ ]]; then
        git stash push -m "auto-stash before update $(date +%Y%m%d-%H%M)"
        STASHED=true
    else
        err "Aborted. Commit or stash changes first."
        exit 1
    fi
fi

# ─── Pull ─────────────────────────────────────────────────────────────────────
info "Pulling latest dotfiles..."
git pull --rebase origin "$(git branch --show-current)"

# ─── Re-apply symlinks ────────────────────────────────────────────────────────
info "Re-applying symlinks..."
bash "$DOTFILES/scripts/install.sh"

# ─── Optional package sync ────────────────────────────────────────────────────
if [[ "${1:-}" == "--packages" ]]; then
    info "Updating packages..."

    if command -v yay &>/dev/null; then
        yay -Syu --noconfirm
    elif command -v paru &>/dev/null; then
        paru -Syu --noconfirm
    else
        sudo pacman -Syu --noconfirm
    fi

    if command -v flatpak &>/dev/null; then
        flatpak update --noninteractive
    fi
fi

# ─── Restore stash if needed ──────────────────────────────────────────────────
if [[ "${STASHED:-false}" == "true" ]]; then
    info "Restoring stashed changes..."
    git stash pop || warn "Could not restore stash — check 'git stash list'"
fi

info "Update complete. Run 'system-check.sh' to verify."
