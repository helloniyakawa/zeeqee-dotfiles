#!/bin/bash
# Auto disable eDP-1 saat HDMI-A-1 terhubung, enable kembali saat dicabut

handle() {
    case $1 in
        monitoradded>>HDMI-A-1)
            hyprctl keyword monitor "eDP-1, disable"
            ;;
        monitorremoved>>HDMI-A-1)
            hyprctl keyword monitor "eDP-1, preferred, auto, 1.5"
            ;;
    esac
}

socat - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do
    handle "$line"
done
