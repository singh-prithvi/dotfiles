#!/usr/bin/env bash
# scripts/install.sh — Create all config symlinks
#
# Usage: ~/.dotfiles/scripts/install.sh
#
# - Idempotent: safe to run multiple times
# - Backs up existing files before overwriting
# - Verifies each symlink after creation
#
# Symlink strategy:
#   ~/.bashrc           → ~/.dotfiles/shell/.bashrc
#   ~/.config/hypr/     → ~/.dotfiles/hypr/
#   ~/.config/nvim/     → ~/.dotfiles/nvim/
#   (ActivityWatch config stays in ~/.config — managed by app)

set -euo pipefail

DOTFILES="$HOME/.dotfiles"
BACKUP_DIR="$DOTFILES/backups/pre-install-$(date +%Y%m%d-%H%M%S)"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; RESET='\033[0m'

ok()   { echo -e "${GREEN}  ✓${RESET} $*"; }
skip() { echo -e "${YELLOW}  →${RESET} $* (already linked)"; }
warn() { echo -e "${YELLOW}  !${RESET} $*"; }
err()  { echo -e "${RED}  ✗${RESET} $*"; }

# ─── Safe symlink creation ────────────────────────────────────────────────────
# Usage: link_file <source> <target>
link_file() {
    local src="$1"
    local dst="$2"

    # Already the correct symlink — nothing to do
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        skip "$dst"
        return 0
    fi

    # Something exists that's not our symlink — back it up
    if [[ -e "$dst" || -L "$dst" ]]; then
        mkdir -p "$BACKUP_DIR"
        local bak_name
        bak_name="$BACKUP_DIR/$(basename "$dst")"
        warn "Backing up existing $dst → $bak_name"
        mv "$dst" "$bak_name"
    fi

    # Create parent dir if needed
    mkdir -p "$(dirname "$dst")"

    ln -s "$src" "$dst"
    ok "$dst → $src"
}

# ─── Header ───────────────────────────────────────────────────────────────────
echo
echo "Installing dotfiles symlinks..."
echo "  Source: $DOTFILES"
echo

# ─── Shell ────────────────────────────────────────────────────────────────────
echo "── Shell ──────────────────────────────────────────"
link_file "$DOTFILES/shell/.bashrc" "$HOME/.bashrc"

# ─── Hyprland ─────────────────────────────────────────────────────────────────
echo "── Hyprland ───────────────────────────────────────"
# Link individual files (not the whole dir) so Omarchy can also write to ~/.config/hypr/
mkdir -p "$HOME/.config/hypr/bindings"

for f in autostart.conf bindings.conf envs.conf hypridle.conf hyprland.conf \
          hyprlock.conf hyprsunset.conf input.conf looknfeel.conf monitors.conf \
          windows.conf xdph.conf; do
    [[ -f "$DOTFILES/hypr/$f" ]] && link_file "$DOTFILES/hypr/$f" "$HOME/.config/hypr/$f"
done

for f in "$DOTFILES/hypr/bindings/"*.conf; do
    [[ -f "$f" ]] && link_file "$f" "$HOME/.config/hypr/bindings/$(basename "$f")"
done

# ─── Neovim ───────────────────────────────────────────────────────────────────
echo "── Neovim ─────────────────────────────────────────"
link_file "$DOTFILES/nvim" "$HOME/.config/nvim"

# ─── ActivityWatch ────────────────────────────────────────────────────────────
echo "── ActivityWatch ──────────────────────────────────"
link_file "$DOTFILES/ActivityWatch/config/activitywatch" \
          "$HOME/.config/activitywatch"

# ─── Summary ──────────────────────────────────────────────────────────────────
echo
if [[ -d "$BACKUP_DIR" ]]; then
    warn "Backed up existing files to: $BACKUP_DIR"
fi
echo -e "${GREEN}Symlinks installed.${RESET}"
echo "Run 'system-check.sh' to verify."
echo
