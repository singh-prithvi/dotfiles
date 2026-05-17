#!/usr/bin/env bash
# shell/functions.sh — Shell functions
# Sourced by .bashrc. Functions are faster than scripts (no fork overhead).
# Add complex logic here instead of one-off scripts where possible.

# ─── Directory ────────────────────────────────────────────────────────────────

# Create directory and cd into it
mkcd() {
    [[ -z "$1" ]] && { echo "Usage: mkcd <dir>"; return 1; }
    mkdir -p "$1" && cd "$1" || return 1
}

# Go up N levels: up 3 → cd ../../..
up() {
    local count="${1:-1}"
    local path=""
    for (( i=0; i<count; i++ )); do
        path="../$path"
    done
    cd "$path" || return 1
}

# ─── Archive ──────────────────────────────────────────────────────────────────

# Universal extract — handles all common formats
# Moved from extract.sh to avoid fork overhead
extract() {
    if [[ ! -f "$1" ]]; then
        echo "extract: '$1' is not a file" >&2
        return 1
    fi
    case "$1" in
        *.tar.*)    tar -xf "$1"    ;;   # GNU tar auto-detects compression
        *.zip)      unzip "$1"      ;;
        *.7z)       7z x "$1"       ;;
        *.rar)      unrar x "$1"    ;;
        *.gz)       gunzip "$1"     ;;
        *.bz2)      bunzip2 "$1"    ;;
        *.xz)       unxz "$1"       ;;
        *.zst)      zstd -d "$1"    ;;
        *)  echo "extract: unsupported format: '$1'" >&2; return 1 ;;
    esac
}

# ─── Search ───────────────────────────────────────────────────────────────────

# Fuzzy find file and open in nvim (requires fzf)
fv() {
    local file
    file=$(fzf --preview 'cat {}' --height 60%) && nvim "$file"
}

# Search file contents with ripgrep and open result in nvim
rgv() {
    [[ -z "$1" ]] && { echo "Usage: rgv <pattern>"; return 1; }
    local file line
    local result
    result=$(rg --line-number "$@" | fzf --delimiter ':' --preview 'bat --color=always {1} --highlight-line {2}' 2>/dev/null)
    [[ -z "$result" ]] && return
    file=$(echo "$result" | cut -d: -f1)
    line=$(echo "$result" | cut -d: -f2)
    nvim +"$line" "$file"
}

# ─── System Info ──────────────────────────────────────────────────────────────

# Quick system info summary
sysinfo() {
    echo "── System ──────────────────────────────"
    echo "  Host:    $(hostname)"
    echo "  Kernel:  $(uname -r)"
    echo "  Shell:   $SHELL"
    echo "  Uptime:  $(uptime -p)"
    echo "── Resources ───────────────────────────"
    echo "  CPU:     $(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)"
    echo "  RAM:     $(free -h | awk '/^Mem:/ {print $3 " used / " $2 " total"}')"
    echo "  Disk:    $(df -h / | awk 'NR==2 {print $3 " used / " $2 " total (" $5 " full)"}')"
}

# Show PATH entries one per line (more readable than the alias)
showpath() {
    echo "$PATH" | tr ':' '\n' | nl
}

# ─── Development ──────────────────────────────────────────────────────────────

# Quick C++ compile and run (function version — no fork, uses $$ for safe tmp)
cpprun() {
    [[ -z "$1" ]] && { echo "Usage: cpprun <file.cpp>"; return 1; }
    local out="/tmp/cpprun-$$"
    g++ "$1" -std=c++20 -Wall -Wextra -Og -o "$out" && "$out"
    local exit_code=$?
    rm -f "$out"
    return $exit_code
}

# Create a Python virtual environment in current directory and activate it
activate() {
    local venv_dir="${1:-.venv}"
    if [[ ! -d "$venv_dir" ]]; then
        echo "Creating venv at $venv_dir..."
        python3 -m venv "$venv_dir"
    fi
    # shellcheck disable=SC1091
    source "$venv_dir/bin/activate"
}

# ─── Git ──────────────────────────────────────────────────────────────────────

# Quick commit with message: qc "fix typo"
qc() {
    [[ -z "$1" ]] && { echo "Usage: qc <message>"; return 1; }
    git add -A && git commit -m "$1"
}

# Show git log with diff for a specific file
glog() {
    git log --follow -p -- "$@"
}

# ─── Misc ─────────────────────────────────────────────────────────────────────

# Create a temporary working directory and cd into it
tmpdir() {
    local dir
    dir=$(mktemp -d)
    echo "Created: $dir"
    cd "$dir" || return 1
}

# Repeat a command N times: repeat 5 echo "hello"
repeat() {
    local n="$1"; shift
    for (( i=0; i<n; i++ )); do "$@"; done
}

# Confirm before running a command: safe rm -rf important/
safe() {
    echo "About to run: $*"
    read -rp "Continue? [y/N] " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] && "$@"
}
