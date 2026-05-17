# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Load Omarchy defaults (aliases, prompt, functions, etc.)
source ~/.local/share/omarchy/default/bash/rc

# Load your personal dotfiles
[ -f ~/.dotfiles/shell/exports.sh ] && source ~/.dotfiles/shell/exports.sh
[ -f ~/.dotfiles/shell/aliases.sh ] && source ~/.dotfiles/shell/aliases.sh
[ -f ~/.dotfiles/shell/functions.sh ] && source ~/.dotfiles/shell/functions.sh

# Add your own quick aliases here if you want
# alias p='python'
