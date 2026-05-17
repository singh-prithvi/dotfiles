#!/usr/bin/env bash
# packages/install.sh — Install all packages from manifest files
#
# Called by bootstrap.sh. Can also be run standalone.
# Usage: packages/install.sh [--dry-run]

set -euo pipefail

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

PACKAGES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RESET='\033[0m'

info() { echo -e "${GREEN}[→]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
run()  {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "  [dry-run] $*"
    else
        "$@"
    fi
}

# ─── Detect AUR helper ────────────────────────────────────────────────────────
AUR_HELPER=""
command -v yay  &>/dev/null && AUR_HELPER="yay"
command -v paru &>/dev/null && AUR_HELPER="${AUR_HELPER:-paru}"

# ─── Install from pacman.txt ──────────────────────────────────────────────────
if [[ -f "$PACKAGES_DIR/pacman.txt" ]]; then
    info "Pacman packages..."
    mapfile -t pkgs < <(grep -v '^\s*#' "$PACKAGES_DIR/pacman.txt" | grep -v '^\s*$' | awk '{print $1}')
    [[ ${#pkgs[@]} -gt 0 ]] && run sudo pacman -S --needed --noconfirm "${pkgs[@]}"
fi

# ─── Install from aur.txt ─────────────────────────────────────────────────────
if [[ -n "$AUR_HELPER" && -f "$PACKAGES_DIR/aur.txt" ]]; then
    info "AUR packages (using $AUR_HELPER)..."
    mapfile -t pkgs < <(grep -v '^\s*#' "$PACKAGES_DIR/aur.txt" | grep -v '^\s*$' | awk '{print $1}')
    [[ ${#pkgs[@]} -gt 0 ]] && run "$AUR_HELPER" -S --needed --noconfirm "${pkgs[@]}"
elif [[ -f "$PACKAGES_DIR/aur.txt" ]]; then
    warn "No AUR helper found. Install yay or paru, then re-run."
fi

# ─── Install from flatpak.txt ─────────────────────────────────────────────────
if command -v flatpak &>/dev/null && [[ -f "$PACKAGES_DIR/flatpak.txt" ]]; then
    info "Flatpak packages..."
    mapfile -t pkgs < <(grep -v '^\s*#' "$PACKAGES_DIR/flatpak.txt" | grep -v '^\s*$' | awk '{print $1}')
    for pkg in "${pkgs[@]}"; do
        run flatpak install --noninteractive flathub "$pkg" || warn "Failed: $pkg"
    done
fi

# ─── Install from python.txt ──────────────────────────────────────────────────
if command -v pip3 &>/dev/null && [[ -f "$PACKAGES_DIR/python.txt" ]]; then
    info "Python packages..."
    run pip3 install --user -r "$PACKAGES_DIR/python.txt"
fi

info "Package installation complete."
