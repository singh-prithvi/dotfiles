#!/bin/bash

cp ~/.bashrc ~/.dotfiles/
cp -r ~/.config/nvim ~/.dotfiles/.config/
cp -r ~/.config/hypr ~/.dotfiles/.config/

echo "Dotfiles synced"
