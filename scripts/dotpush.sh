#!/bin/bash

cd ~/.dotfiles || exit

git add .
git commit -m "${1:-update dotfiles}"
git push
