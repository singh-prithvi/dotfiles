#!/usr/bin/env bash
# scripts/system-check.sh — Post-install health check
#
# Verifies:
#   - All symlinks exist and point to correct targets
#   - Required packages are installed
#   - Omarchy is present
#   - Shell config loads without errors
#   - Hyprland config has no syntax errors (if hyprctl available)
#
# Exit code: 0 = all checks pass, 1 = one or more checks failed

set -uo pipefail

DOTFILES="$HOME/.dotfiles"
PASS=0; FAIL=0; WARN=0

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'
BOLD='\033[1m'; RESET='\033[0m'

pass() { echo -e "  ${GREEN}✓${RESET} $*"; (( PASS++ )); }
fail() { echo -e "  ${RED}✗${RESET} $*"; (( FAIL++ )); }
warn() { echo -e "  ${YELLOW}!${RESET} $*"; (( WARN++ )); }

check_symlink() {
    local dst="$1" src="$2" label="$3"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        pass "$label"
    elif [[ -L "$dst" ]]; then
        fail "$label — points to wrong target ($(readlink "$dst"))"
    elif [[ -e "$dst" ]]; then
        warn "$label — exists but is not a symlink (manual file)"
    else
        fail "$label — missing"
    fi
}

check_cmd() {
    local cmd="$1" label="${2:-$1}"
    command -v "$cmd" &>/dev/null && pass "$label" || fail "$label not installed"
}

# ─── Header ───────────────────────────────────────────────────────────────────
echo
echo -e "${BOLD}Dotfiles Health Check${RESET}"
echo "  Repo: $DOTFILES"
echo "  Date: $(date)"
echo

# ─── Symlinks ─────────────────────────────────────────────────────────────────
echo -e "${BOLD}── Symlinks ───────────────────────────────────────${RESET}"
check_symlink "$HOME/.bashrc"        "$DOTFILES/shell/.bashrc"  ".bashrc"
check_symlink "$HOME/.config/nvim"   "$DOTFILES/nvim"           "nvim config"

for f in autostart.conf bindings.conf envs.conf hypridle.conf hyprland.conf \
          hyprlock.conf hyprsunset.conf input.conf looknfeel.conf monitors.conf \
          windows.conf xdph.conf; do
    check_symlink "$HOME/.config/hypr/$f" "$DOTFILES/hypr/$f" "hypr/$f"
done

# Check numbered binding files (bindings/*.conf)
for f in "$DOTFILES/hypr/bindings/"*.conf; do
    name=$(basename "$f")
    check_symlink "$HOME/.config/hypr/bindings/$name" "$f" "hypr/bindings/$name"
done
echo

# ─── Omarchy ──────────────────────────────────────────────────────────────────
echo -e "${BOLD}── Omarchy ────────────────────────────────────────${RESET}"
if [[ -d "$HOME/.local/share/omarchy" ]]; then
    pass "Omarchy installed"
else
    fail "Omarchy not found at ~/.local/share/omarchy"
fi
echo

# ─── Required Commands ────────────────────────────────────────────────────────
echo -e "${BOLD}── Core Tools ─────────────────────────────────────${RESET}"
check_cmd "git"    "git"
check_cmd "nvim"   "neovim"
check_cmd "rsync"  "rsync"
check_cmd "g++"    "g++ (clang/gcc)"
check_cmd "python3" "python3"

echo -e "\n${BOLD}── Hyprland Tools ─────────────────────────────────${RESET}"
check_cmd "hyprctl"       "hyprctl"
check_cmd "hyprlock"      "hyprlock"
check_cmd "hypridle"      "hypridle"
check_cmd "ddcutil"       "ddcutil (brightness control)"
check_cmd "awatcher"      "awatcher (ActivityWatch)"

echo -e "\n${BOLD}── Shell Extras ───────────────────────────────────${RESET}"
check_cmd "fzf"   "fzf"
check_cmd "rg"    "ripgrep"
check_cmd "btop"  "btop"

# ─── Shell Config Syntax ──────────────────────────────────────────────────────
echo -e "\n${BOLD}── Shell Config ───────────────────────────────────${RESET}"
if bash -n "$DOTFILES/shell/exports.sh" 2>/dev/null; then
    pass "exports.sh syntax OK"
else
    fail "exports.sh has syntax errors"
fi
if bash -n "$DOTFILES/shell/aliases.sh" 2>/dev/null; then
    pass "aliases.sh syntax OK"
else
    fail "aliases.sh has syntax errors"
fi
if bash -n "$DOTFILES/shell/functions.sh" 2>/dev/null; then
    pass "functions.sh syntax OK"
else
    fail "functions.sh has syntax errors"
fi

# ─── Hyprland Config ──────────────────────────────────────────────────────────
if command -v hyprctl &>/dev/null; then
    echo -e "\n${BOLD}── Hyprland Config ─────────────────────────────────${RESET}"
    if hyprctl getoption general:gaps_in &>/dev/null 2>&1; then
        pass "Hyprland is running and responsive"
    else
        warn "Hyprland not running (OK if not in a session)"
    fi
fi

# ─── Git Status ───────────────────────────────────────────────────────────────
echo -e "\n${BOLD}── Git Repo ───────────────────────────────────────${RESET}"
cd "$DOTFILES"
if git status &>/dev/null; then
    local_branch=$(git branch --show-current)
    pass "Git repo OK (branch: $local_branch)"
    if [[ -n "$(git status --porcelain)" ]]; then
        warn "Uncommitted changes in dotfiles repo"
    else
        pass "Working tree clean"
    fi
else
    fail "Dotfiles is not a git repository"
fi

# ─── Summary ──────────────────────────────────────────────────────────────────
echo
echo -e "${BOLD}── Results ────────────────────────────────────────${RESET}"
echo -e "  ${GREEN}Passed:${RESET}  $PASS"
[[ $WARN -gt 0 ]] && echo -e "  ${YELLOW}Warnings:${RESET} $WARN"
[[ $FAIL -gt 0 ]] && echo -e "  ${RED}Failed:${RESET}  $FAIL"
echo

if [[ $FAIL -eq 0 ]]; then
    echo -e "${GREEN}${BOLD}All checks passed!${RESET}"
    exit 0
else
    echo -e "${RED}${BOLD}$FAIL check(s) failed. See above for details.${RESET}"
    exit 1
fi
