#!/bin/bash

echo "Cleaning old cache..."

find "$HOME/.cache" -type f -mtime +7 -delete 2>/dev/null

find "$HOME/Downloads" \
    -name "*.part" \
    -mtime +2 \
    -delete 2>/dev/null

find /tmp \
    -user "$USER" \
    -mindepth 1 \
    -mtime +2 \
    -delete 2>/dev/null

find "$HOME/temp" \
    -mindepth 1 \
    -mtime +3 \
    -delete 2>/dev/null

echo "Done"

echo "temp cleanup ran at $(date)" >> "$HOME/.temp-clean.log"
