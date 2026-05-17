#!/usr/bin/env bash
# scripts/dotpush.sh — Stage, commit, and push dotfiles
#
# Usage:
#   dotpush.sh              → auto-generates commit message
#   dotpush.sh "my message" → uses provided message

set -euo pipefail

cd "$HOME/.dotfiles" || exit 1

# Check there's something to commit
if [[ -z "$(git status --porcelain)" ]]; then
    echo "Nothing to commit — working tree clean."
    exit 0
fi

# Auto-generate message from changed files if none provided
if [[ -n "${1:-}" ]]; then
    MSG="$1"
else
    CHANGED=$(git status --porcelain | awk '{print $2}' | head -3 | paste -sd ', ')
    MSG="update: $CHANGED"
fi

git add -A
git commit -m "$MSG"
git push

echo "Pushed: $MSG"
