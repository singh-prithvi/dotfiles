#!/bin/bash

[ -z "$1" ] && {
    echo "Usage: cpp-run <file.cpp>"
    exit
}

g++ "$1" \
    -std=c++20 \
    -Wall \
    -Wextra \
    -o /tmp/a.out &&
/tmp/a.out
