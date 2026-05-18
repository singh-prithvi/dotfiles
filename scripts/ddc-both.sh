#!/usr/bin/env bash
# scripts/ddc-both.sh — Enable both monitors / ensure active inputs
#
# Called by SUPER+F3 in hypr/bindings/60_display.conf
# Use this to recover after one monitor goes dark or loses signal.
# Requires: ddcutil + i2c-dev kernel module
#
# This script switches both monitors to their expected inputs simultaneously.
# Adjust VCP values to match your cable layout (see ddc-dp1.sh for reference).

# Primary monitor (DP-1) → DisplayPort input
ddcutil --display 1 setvcp 60 15 --noverify &

# Secondary monitor (HDMI-A-1) → HDMI input
ddcutil --display 2 setvcp 60 17 --noverify &

# Also ensure DPMS is on
hyprctl dispatch dpms on

wait
