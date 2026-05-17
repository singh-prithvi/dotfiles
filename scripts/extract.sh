#!/bin/bash

if [ -f "$1" ]; then
    case "$1" in
        *.tar.gz) tar -xzf "$1" ;;
        *.zip) unzip "$1" ;;
        *.tar.xz) tar -xJf "$1" ;;
        *.7z) 7z x "$1" ;;
        *) echo "unsupported" ;;
    esac
fi
