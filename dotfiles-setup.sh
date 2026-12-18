#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/frankenfr/dotfiles"
REPO_DIR="$HOME/dotfiles"
PACKAGES=(fish git nvim tmux gnupg fontconfig ghostty starship yazi zsh )   # only what exists in your repo

command -v stow &>/dev/null || { echo "Install stow first"; exit 1; }

[ -d "$REPO_DIR" ] || git clone "$REPO_URL" "$REPO_DIR"
cd "$REPO_DIR"

# Create ~/.gnupg with correct permissions BEFORE stowing, otherwise stow
# creates it as 755 and gpg complains about unsafe permissions
mkdir -p "$HOME/.gnupg"
chmod 700 "$HOME/.gnupg"

backup_conflicts() {
  local pkg="$1"
  local backup="$HOME/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  local f rel target
  while IFS= read -r f; do
    rel="${f#./}"
    target="$HOME/$rel"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      mkdir -p "$backup/$(dirname "$rel")"
      mv "$target" "$backup/$rel"
      echo "Backed up $target -> $backup/$rel"
    fi
  done < <(cd "$pkg" && find . -type f)
}

for pkg in "${PACKAGES[@]}"; do
  if [ -d "$pkg" ]; then
    backup_conflicts "$pkg"
    stow --no-folding -v "$pkg"
  else
    echo "Skipping $pkg (not in repo)"
  fi
done

git config core.hooksPath .githooks

echo -e '\e[33mDotfiles linked. Start a new fish session: exec fish\e[0m'
