#!/usr/bin/env bash
# Tampilkan semua keybinding yang punya deskripsi (bindd) ala Omarchy Super+K.

mods() {
  local m=$1 out=()
  ((m & 64)) && out+=(SUPER)
  ((m & 4)) && out+=(CTRL)
  ((m & 8)) && out+=(ALT)
  ((m & 1)) && out+=(SHIFT)
  local IFS=+
  echo "${out[*]}"
}

hyprctl binds -j | jq -r '.[] | select(.has_description) | "\(.modmask)\t\(.key)\t\(.description)"' |
  while IFS=$'\t' read -r modmask key desc; do
    combo=$(mods "$modmask")
    printf '%-32s %s\n' "${combo:+$combo + }$key" "$desc"
  done | fzf --prompt 'Keybinding> ' --no-sort --layout reverse
