#!/usr/bin/env bash
set -euo pipefail

FLATPAKS=(com.spotify.Client com.discordapp.Discord com.google.Chrome)

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
for app in "${FLATPAKS[@]}"; do
  flatpak info "$app" &>/dev/null || flatpak install --user --noninteractive -y flathub "$app"
done
