#!/usr/bin/env bash
# shell/exports.sh — Environment variables and PATH
# Sourced by .bashrc on every interactive shell start.
# Keep this fast: no subshells, no slow commands, no blocking calls.

# ─── PATH ─────────────────────────────────────────────────────────────────────
# Personal scripts (dotfiles scripts auto-available by name)
export PATH="$HOME/.dotfiles/scripts:$PATH"

# Local user bin (common convention for personal compiled tools)
[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"

# ─── Editor ───────────────────────────────────────────────────────────────────
export EDITOR="nvim"
export VISUAL="nvim"

# ─── Pager ────────────────────────────────────────────────────────────────────
export PAGER="less"
export LESS="-R --quit-if-one-screen --no-init"

# ─── Language / Locale ────────────────────────────────────────────────────────
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# ─── XDG Base Dirs (many tools respect these) ─────────────────────────────────
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# ─── History ──────────────────────────────────────────────────────────────────
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL="ignoredups:erasedups"

# ─── Machine-Specific Overrides ───────────────────────────────────────────────
# NOTE: local.sh is sourced in .bashrc (after all other dotfiles), not here.
# This avoids double-sourcing. Edit ~/.dotfiles/shell/local.sh for host-specific vars.
