#!/usr/bin/env bash
# shell/aliases.sh — Shell aliases
# Sourced by .bashrc. Keep aliases simple — move complex logic to functions.sh

# ─── Dotfiles ─────────────────────────────────────────────────────────────────
alias dots='cd ~/.dotfiles'
alias dotpush='dotpush.sh'
alias dotcheck='system-check.sh'

# ─── Navigation ───────────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'

# ─── Listing ──────────────────────────────────────────────────────────────────
# Use eza if available (faster, better output), fall back to ls
if command -v eza &>/dev/null; then
    alias ls='eza --group-directories-first'
    alias ll='eza -lah --group-directories-first --git'
    alias lt='eza --tree --level=2 --group-directories-first'
    alias ltt='eza --tree --level=3 --group-directories-first'
else
    alias ls='ls --color=auto --group-directories-first'
    alias ll='ls -lahF'
fi

# ─── Editor ───────────────────────────────────────────────────────────────────
alias v='nvim'
alias vi='nvim'
alias vim='nvim'

# ─── Git ──────────────────────────────────────────────────────────────────────
alias gs='git status'
# alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate -15'
# alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'

# ─── System ───────────────────────────────────────────────────────────────────
alias grep='grep --color=auto'
alias df='df -h'
alias du='du -sh'
alias free='free -h'
alias ps='ps aux'
alias top='btop 2>/dev/null || htop 2>/dev/null || top'

# ─── Safety ───────────────────────────────────────────────────────────────────
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# ─── Package Management ───────────────────────────────────────────────────────
alias pac='sudo pacman'
alias pacs='sudo pacman -S'
alias pacr='sudo pacman -Rs'
alias pacu='sudo pacman -Syu'
alias pacq='pacman -Ss'

# Use yay or paru if available
if command -v yay &>/dev/null; then
    alias aur='yay'
    alias aurs='yay -S'
    alias auru='yay -Syu'
elif command -v paru &>/dev/null; then
    alias aur='paru'
    alias aurs='paru -S'
    alias auru='paru -Syu'
fi

# ─── Python ───────────────────────────────────────────────────────────────────
alias py='python3'
alias pip='pip3'
alias venv='python3 -m venv'

# ─── Clipboard (Wayland) ──────────────────────────────────────────────────────
alias clip='wl-copy'
alias paste='wl-paste'

# ─── Battery capping ──────────────────────────────────────────────────────────
alias bat100='echo 100 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold'
alias bat80='echo 80 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold'
alias bat60='echo 60 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold'
alias batcheck='cat /sys/class/power_supply/BAT0/charge_control_end_threshold'

# ─── Misc ─────────────────────────────────────────────────────────────────────
alias reload='source ~/.bashrc'
alias path='echo $PATH | tr ":" "\n"'        # print PATH one entry per line
alias ports='ss -tulnp'                       # show listening ports
alias myip='curl -s ifconfig.me'
alias weather='curl -s wttr.in'
