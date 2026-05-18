#!/usr/bin/env bash
# scripts/dotsync.sh — Show symlink status between dotfiles and live config
#
# Usage: dotsync.sh
#
# READ-ONLY diagnostic — it does NOT copy or move files.
# Dotfiles are managed via symlinks: edit source in ~/.dotfiles/, never the target.
#
# To push changes:   dotpush.sh
# To pull + relink:  update.sh
# To verify health:  system-check.sh

DOTFILES="$HOME/.dotfiles"
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; RESET='\033[0m'

ok()   { echo -e "  ${GREEN}✓${RESET} $*"; }
warn() { echo -e "  ${YELLOW}!${RESET} $*"; }
err()  { echo -e "  ${RED}✗${RESET} $*"; }

echo
echo "Dotfiles symlink status — $(date)"
echo "Source: $DOTFILES"
echo

check() {
    local dst="$1" src="$2" label="$3"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        ok "$label"
    elif [[ -L "$dst" ]]; then
        warn "$label → WRONG target: $(readlink "$dst")"
    elif [[ -e "$dst" ]]; then
        warn "$label → exists but is NOT a symlink (real file)"
    else
        err "$label → MISSING"
    fi
}

check "$HOME/.bashrc"       "$DOTFILES/shell/.bashrc"  ".bashrc"
check "$HOME/.config/nvim"  "$DOTFILES/nvim"           "nvim config"

for f in autostart.conf bindings.conf envs.conf hypridle.conf hyprland.conf \
          hyprlock.conf hyprsunset.conf input.conf looknfeel.conf monitors.conf \
          windows.conf xdph.conf; do
    check "$HOME/.config/hypr/$f" "$DOTFILES/hypr/$f" "hypr/$f"
done

for f in "$DOTFILES/hypr/bindings/"*.conf; do
    name=$(basename "$f")
    check "$HOME/.config/hypr/bindings/$name" "$f" "hypr/bindings/$name"
done

check "$HOME/.config/activitywatch" \
      "$DOTFILES/ActivityWatch/config/activitywatch" "activitywatch config"

echo
echo "Run 'install.sh' to fix missing/wrong symlinks."
echo
