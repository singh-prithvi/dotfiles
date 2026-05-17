#!/bin/bash

rsync -avh ~/Documents ~/backup/
rsync -avh ~/.dotfiles ~/backup/

echo "Backup done"
