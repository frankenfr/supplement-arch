#!/bin/bash

# Print the logo
print_logo() {
    cat << "EOF"
    ______                _ __    __     
   / ____/______  _______(_) /_  / /__   
  / /   / ___/ / / / ___/ / __ \/ / _ \  
 / /___/ /  / /_/ / /__/ / /_/ / /  __/  Arch Linux System Tool
 \____/_/   \__,_/\___/_/_.___/_/\___/   modified

EOF
}

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Where your dotfiles repo lives (override with: DOTFILES_DIR=/path ./run.sh)
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# Parse command line arguments
DEV_ONLY=false
SKIP_DOTFILES=false
while [[ "$#" -gt 0 ]]; do
  case $1 in
    --dev-only) DEV_ONLY=true; shift ;;
    --no-dotfiles) SKIP_DOTFILES=true; shift ;;
    *) echo "Unknown parameter: $1"; exit 1 ;;
  esac
done

# Link every package folder in $DOTFILES_DIR into $HOME with stow.
# Existing real files that would block stow are moved to a backup folder first.
link_dotfiles() {
  if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo "No dotfiles found at $DOTFILES_DIR, skipping"
    return 0
  fi
  if ! command -v stow &> /dev/null; then
    echo "WARNING: stow is not installed, skipping dotfiles"
    return 0
  fi

  local backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  local pkg_path pkg file rel target
  local backed_up=0

  for pkg_path in "$DOTFILES_DIR"/*/; do
    pkg="$(basename "$pkg_path")"

    # Move real files out of the way (symlinks already managed by stow are left alone)
    while IFS= read -r -d '' file; do
      rel="${file#"$pkg_path"}"
      target="$HOME/$rel"
      if [[ -e "$target" && ! -L "$target" ]]; then
        mkdir -p "$backup_dir/$(dirname "$rel")"
        mv "$target" "$backup_dir/$rel"
        echo "Backed up ~/$rel"
        backed_up=$((backed_up + 1))
      fi
    done < <(find "$pkg_path" \( -type f -o -type l \) -print0)

    if stow --dir="$DOTFILES_DIR" --target="$HOME" --restow "$pkg"; then
      echo "Linked $pkg"
    else
      echo "WARNING: could not link $pkg, continuing"
    fi
  done

  if (( backed_up > 0 )); then
    echo "Your previous files are saved in $backup_dir"
  fi
}

# Clear screen and show logo
clear 2>/dev/null || true
print_logo

# Exit on any error
set -e

# Source utility functions
source utils.sh

# Source the package list
if [ ! -f "packages.conf" ]; then
  echo "Error: packages.conf not found!"
  exit 1
fi

source packages.conf

if [[ "$DEV_ONLY" == true ]]; then
  echo "Starting development-only setup..."
else
  echo "Starting full system setup..."
fi

# Update the system first
echo "Updating system..."
sudo pacman -Syu --noconfirm

# Install yay AUR helper if not present
if ! command -v yay &> /dev/null; then
  echo "Installing yay AUR helper..."
  sudo pacman -S --needed git base-devel --noconfirm
  if [[ ! -d "yay" ]]; then
    echo "Cloning yay repository..."
  else
    echo "yay directory already exists, removing it..."
    rm -rf yay
  fi

  git clone https://aur.archlinux.org/yay.git

  cd yay
  echo "building yay.... yaaaaayyyyy"
  makepkg -si --noconfirm
  cd ..
  rm -rf yay
else
  echo "yay is already installed"
fi

# Install packages by category
# Groups installed in both modes (--dev-only and full)
install_dev_groups() {
  echo "Installing base system tools..."
  install_packages "${BASE[@]}"

  echo "Installing shells and prompt..."
  install_packages "${SHELLS[@]}"

  echo "Installing terminals..."
  install_packages "${TERMINALS[@]}"

  echo "Installing command-line tools..."
  install_packages "${CLI_TOOLS[@]}"

  echo "Installing development tools..."
  install_packages "${DEV_TOOLS[@]}"

  echo "Installing security tools..."
  install_packages "${SECURITY[@]}"

  echo "Installing network tools..."
  install_packages "${NETWORK_TOOLS[@]}"
}

if [[ "$DEV_ONLY" == true ]]; then
  # Only install essential development packages
  install_dev_groups
else
  # Install all packages
  install_dev_groups

  echo "Installing system maintenance tools..."
  install_packages "${MAINTENANCE[@]}"
  
  echo "Installing desktop environment..."
  install_packages "${DESKTOP[@]}"
  
  echo "Installing office packages..."
  install_packages "${OFFICE[@]}"
  
  echo "Installing media packages..."
  install_packages "${MEDIA[@]}"
  
  echo "Installing fonts..."
  install_packages "${FONTS[@]}"
  
  # Enable services
  echo "Configuring services..."
  for service in "${SERVICES[@]}"; do
    if ! systemctl cat "$service" &> /dev/null; then
      echo "$service is not installed, skipping"
    elif systemctl is-enabled "$service" &> /dev/null; then
      echo "$service is already enabled"
    elif is_display_manager "$service" && [[ -L /etc/systemd/system/display-manager.service ]]; then
      echo "Another display manager is already enabled, skipping $service"
    else
      echo "Enabling $service..."
      sudo systemctl enable "$service"
    fi
  done
  
  # Install flatpaks
  echo "Installing flatpaks..."
  bash "$SCRIPT_DIR/install-flatpaks.sh" || echo "WARNING: flatpaks failed, continuing"
fi

# Link dotfiles (both modes)
if [[ "$SKIP_DOTFILES" == true ]]; then
  echo "Skipping dotfiles (--no-dotfiles)"
else
  echo "Linking dotfiles from $DOTFILES_DIR..."
  link_dotfiles
fi

echo -e '\e[33mSetup complete! You may want to reboot your system.\e[0m'
