#!/usr/bin/env bash

set -euo pipefail

if ! pacman -Q tmux &>/dev/null; then
  echo "tmux is not installed."
  exit 1
fi

TPM_DIR="$HOME/.tmux/plugins/tpm"

# Check if TPM is already installed
if [ -d "$TPM_DIR" ]; then
  echo "TPM is already installed in $TPM_DIR"
else
  echo "Installing Tmux Plugin Manager (TPM)..."
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

if [ ! -f "$HOME/.tmux.conf" ]; then
  echo "$HOME/.tmux.conf not found, run ./dotfiles-setup.sh first."
  exit 1
fi

# TPM reads this from the tmux server. Set it for a new server and for one that
# was started before the dotfiles were linked.
export TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/"
tmux set-environment -g TMUX_PLUGIN_MANAGER_PATH "$TMUX_PLUGIN_MANAGER_PATH" 2>/dev/null || true

echo "Installing tmux plugins..."
"$TPM_DIR/bin/install_plugins"

echo -e "\e[33mTPM and plugins installed successfully!\e[0m"
echo "If tmux is already running, reload it with: tmux source-file ~/.tmux.conf"
