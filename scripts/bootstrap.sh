#!/usr/bin/env bash
# scripts/bootstrap.sh — Full new machine setup
#
# Usage: ~/.dotfiles/scripts/bootstrap.sh
#
# What it does:
#   1. Checks prerequisites (Omarchy, yay/paru, etc.)
#   2. Installs all packages from packages/ lists
#   3. Creates all symlinks via install.sh
#   4. Runs health check
#
# Safe to re-run (idempotent).

set -euo pipefail

DOTFILES="$HOME/.dotfiles"
LOG_FILE="$DOTFILES/backups/bootstrap-$(date +%Y%m%d-%H%M%S).log"

# ─── Colors ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${BLUE}[INFO]${RESET} $*" | tee -a "$LOG_FILE"; }
success() { echo -e "${GREEN}[OK]${RESET}   $*" | tee -a "$LOG_FILE"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET} $*" | tee -a "$LOG_FILE"; }
error()   { echo -e "${RED}[ERR]${RESET}  $*" | tee -a "$LOG_FILE"; }
die()     { error "$*"; exit 1; }

# ─── Header ───────────────────────────────────────────────────────────────────
echo -e "${BOLD}"
echo "╔══════════════════════════════════════════════╗"
echo "║      Dotfiles Bootstrap — New Machine        ║"
echo "╚══════════════════════════════════════════════╝"
echo -e "${RESET}"
info "Logging to: $LOG_FILE"
echo

# ─── Prerequisite Checks ──────────────────────────────────────────────────────
info "Checking prerequisites..."

[[ -d "$DOTFILES" ]] || die "Dotfiles not found at $DOTFILES. Clone the repo first."

if [[ ! -d "$HOME/.local/share/omarchy" ]]; then
    warn "Omarchy not detected at ~/.local/share/omarchy"
    warn "Some configs depend on Omarchy. Install it: https://omarchy.org"
    read -rp "Continue anyway? [y/N] " reply
    [[ "$reply" =~ ^[Yy]$ ]] || exit 1
else
    success "Omarchy detected"
fi

command -v git &>/dev/null || die "git is required"
success "git available"

# Detect AUR helper
AUR_HELPER=""
if command -v yay &>/dev/null; then
    AUR_HELPER="yay"
elif command -v paru &>/dev/null; then
    AUR_HELPER="paru"
else
    warn "No AUR helper (yay/paru) found. AUR packages will be skipped."
fi
[[ -n "$AUR_HELPER" ]] && success "AUR helper: $AUR_HELPER"

echo

# ─── Package Installation ─────────────────────────────────────────────────────
info "Installing packages..."

PACKAGES_DIR="$DOTFILES/packages"

# Pacman packages
if [[ -f "$PACKAGES_DIR/pacman.txt" ]]; then
    info "Installing pacman packages..."
    # Filter comments and blank lines
    mapfile -t PACMAN_PKGS < <(grep -v '^\s*#' "$PACKAGES_DIR/pacman.txt" | grep -v '^\s*$')
    if [[ ${#PACMAN_PKGS[@]} -gt 0 ]]; then
        sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}" 2>&1 | tee -a "$LOG_FILE" || warn "Some pacman packages failed"
        success "Pacman packages done"
    fi
fi

# AUR packages
if [[ -n "$AUR_HELPER" && -f "$PACKAGES_DIR/aur.txt" ]]; then
    info "Installing AUR packages..."
    mapfile -t AUR_PKGS < <(grep -v '^\s*#' "$PACKAGES_DIR/aur.txt" | grep -v '^\s*$')
    if [[ ${#AUR_PKGS[@]} -gt 0 ]]; then
        "$AUR_HELPER" -S --needed --noconfirm "${AUR_PKGS[@]}" 2>&1 | tee -a "$LOG_FILE" || warn "Some AUR packages failed"
        success "AUR packages done"
    fi
fi

# Flatpak packages
if command -v flatpak &>/dev/null && [[ -f "$PACKAGES_DIR/flatpak.txt" ]]; then
    info "Installing flatpak packages..."
    mapfile -t FLATPAK_PKGS < <(grep -v '^\s*#' "$PACKAGES_DIR/flatpak.txt" | grep -v '^\s*$')
    for pkg in "${FLATPAK_PKGS[@]}"; do
        flatpak install --noninteractive flathub "$pkg" 2>&1 | tee -a "$LOG_FILE" || warn "Flatpak failed: $pkg"
    done
    success "Flatpak packages done"
elif [[ -f "$PACKAGES_DIR/flatpak.txt" ]]; then
    warn "flatpak not installed — skipping flatpak packages"
fi

# Python packages
if command -v pip3 &>/dev/null && [[ -f "$PACKAGES_DIR/python.txt" ]]; then
    info "Installing pip packages..."
    pip3 install --user -r "$PACKAGES_DIR/python.txt" 2>&1 | tee -a "$LOG_FILE" || warn "Some pip packages failed"
    success "Python packages done"
fi

echo

# ─── Symlinks ─────────────────────────────────────────────────────────────────
info "Creating symlinks..."
bash "$DOTFILES/scripts/install.sh"
echo

# ─── Post-Install Health Check ────────────────────────────────────────────────
info "Running health check..."
bash "$DOTFILES/scripts/system-check.sh"
echo

# ─── Done ─────────────────────────────────────────────────────────────────────
echo -e "${GREEN}${BOLD}"
echo "╔══════════════════════════════════════════════╗"
echo "║          Bootstrap Complete! ✓               ║"
echo "╚══════════════════════════════════════════════╝"
echo -e "${RESET}"
echo "Next steps:"
echo "  1. Log out and back in (or restart Hyprland)"
echo "  2. cp ~/.dotfiles/shell/local.sh.template ~/.dotfiles/shell/local.sh"
echo "  3. Edit local.sh with machine-specific settings"
echo "  4. Run: system-check.sh to verify everything"
echo "  5. See README.md for keybinding reference"
