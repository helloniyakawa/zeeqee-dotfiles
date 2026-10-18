#!/usr/bin/env bash
# Universal copy/paste ala Omarchy: Super+C/V kirim Ctrl+C/V,
# atau Ctrl+Shift+C/V kalau window aktif adalah terminal.

key=$1
class=$(hyprctl activewindow -j | jq -r '.class')

case $class in
  com.mitchellh.ghostty | kitty | Alacritty | foot) mods="CTRL SHIFT" ;;
  *) mods="CTRL" ;;
esac

hyprctl dispatch sendshortcut "$mods, $key, activewindow" >/dev/null
