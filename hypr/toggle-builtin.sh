#!/bin/bash
STATUS=$(hyprctl monitors all | grep -A30 "eDP-1" | grep "disabled:" | awk '{print $2}')

if [ "$STATUS" = "true" ]; then
    hyprctl keyword monitor "eDP-1, preferred, auto, 1.5"
else
    hyprctl keyword monitor "eDP-1, disable"
fi
