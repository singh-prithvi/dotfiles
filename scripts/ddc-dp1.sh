#!/usr/bin/env bash
# scripts/ddc-dp1.sh — Switch monitor inputs to DP-1 (DisplayPort)
#
# Called by SUPER+F1 in hypr/bindings/60_display.conf
# Requires: ddcutil + i2c-dev kernel module (modprobe i2c-dev)
#
# SETUP: Run 'ddcutil detect' and 'ddcutil capabilities' to find:
#   - Display numbers for your monitors
#   - VCP code 60 (Input Source) and its values for each input type
#
# Common input source values (vary by monitor brand — verify with ddcutil):
#   HDMI-1 = 17   HDMI-2 = 18   DisplayPort-1 = 15   DisplayPort-2 = 16
#
# Edit the display numbers and VCP values below to match your setup.

# Display 1 (primary, e.g. DP-1) → switch to DisplayPort input
ddcutil --display 1 setvcp 60 15 --noverify

# Display 2 (secondary, e.g. HDMI-A-1) → switch to DisplayPort input
# Uncomment and adjust if your second monitor also has a DP input:
# ddcutil --display 2 setvcp 60 15 --noverify
