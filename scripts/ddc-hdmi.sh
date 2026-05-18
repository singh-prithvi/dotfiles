#!/usr/bin/env bash
# scripts/ddc-hdmi.sh — Switch monitor inputs to HDMI
#
# Called by SUPER+F2 in hypr/bindings/60_display.conf
# Requires: ddcutil + i2c-dev kernel module
#
# See ddc-dp1.sh for setup instructions and VCP value reference.

# Display 1 (primary) → switch to HDMI input
ddcutil --display 1 setvcp 60 17 --noverify

# Display 2 (secondary) → switch to HDMI input
# ddcutil --display 2 setvcp 60 17 --noverify
