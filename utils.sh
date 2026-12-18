#!/usr/bin/env bash

set -euo pipefail

# Function to check if a package is installed
is_installed() {
  pacman -Qi "$1" &> /dev/null
}

# Function to check if a package group is installed
is_group_installed() {
  pacman -Qg "$1" &> /dev/null
}

# Function to check if a service is a display manager (only one can be enabled)
is_display_manager() {
  [[ "$(systemctl cat "$1" 2> /dev/null)" == *"Alias=display-manager.service"* ]]
}

# Function to install packages if not already installed
install_packages() {
  local to_install=()
  for pkg in "$@"; do
    if [[ ! "$pkg" =~ ^[a-zA-Z0-9][a-zA-Z0-9@._+-]*$ ]]; then
      echo "ERROR: '$pkg' is not a valid package name, check packages.conf" >&2
      return 1
    fi
    if ! is_installed "$pkg" && ! is_group_installed "$pkg"; then
      to_install+=("$pkg")
    fi
  done

  if [ ${#to_install[@]} -ne 0 ]; then
    echo "Installing: ${to_install[*]}"
    yay -S --needed --noconfirm "${to_install[@]}"
  fi
}
