#!/usr/bin/env bash

set -euo pipefail

# GitHub CLI extensions to install (owner/repo)
EXTENSIONS=(
  GitHubSecurityLab/gh-secure
)

if ! command -v gh &>/dev/null; then
  echo "gh is not installed, run ./run.sh first."
  exit 1
fi

if ! gh auth status &>/dev/null; then
  echo "Not logged in to GitHub, run: gh auth login"
  exit 1
fi

installed="$(gh extension list)"
for ext in "${EXTENSIONS[@]}"; do
  if grep -qiF "$ext" <<< "$installed"; then
    echo "$ext is already installed"
  else
    echo "Installing $ext..."
    gh extension install "$ext"
  fi
done

echo -e '\e[33mGitHub CLI extensions installed.\e[0m'
