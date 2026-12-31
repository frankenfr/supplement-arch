#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/frankenfr/dotfiles"
REPO_DIR="$HOME/dotfiles"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES=(fish zsh git nvim tmux gnupg fontconfig ghostty alacritty starship yazi asciinema)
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
  local f rel target repo
  repo="$(realpath "$REPO_DIR")"
  while IFS= read -r f; do
    rel="${f#./}"
    target="$HOME/$rel"
    # Skip files that are already part of the repo, reached through a linked
    # directory. Moving those would take them out of the repo itself.
    if [ -e "$target" ] && [[ "$(realpath "$target")" == "$repo"/* ]]; then
      continue
    fi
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

# Use the same gitleaks hook in other repos, since git doesn't share hooks:
# everything under my-projects/ (included by git/.gitconfig) and this repo
if [ -x "$REPO_DIR/.githooks/pre-commit" ]; then
  mkdir -p "$HOME/.config/git"
  git config --file "$HOME/.config/git/my-projects.inc" core.hooksPath "$REPO_DIR/.githooks"
  if [ -e "$SCRIPT_DIR/.git" ]; then
    git -C "$SCRIPT_DIR" config core.hooksPath "$REPO_DIR/.githooks"
  fi
  echo "gitleaks pre-commit hook enabled"
fi

echo -e '\e[33mDotfiles linked. Start a new fish session: exec fish\e[0m'
