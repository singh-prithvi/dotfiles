#!/bin/bash

echo "Cleaning old cache..."

find ~/.cache -type f -mtime +7 -delete
find ~/Downloads -name "*.part" -mtime +2 -delete
find /tmp -user "$USER" -mtime +2 -delete

echo "Done"
