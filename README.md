# supplement-arch

Post-install scripts that turn a fresh **Arch Linux** or **CachyOS** (KDE Plasma) install into a ready-to-use development desktop: packages, flatpaks, dotfiles, tmux plugins and a fully configured Neovim.

Derived from [typecraft's](https://github.com/typecraft-dev) GNOME setup and adapted for Arch + KDE Plasma + fish.

Tested on a fresh install of:

- Arch Linux (KDE Plasma)
- CachyOS (KDE Plasma)

## What you get

| Area | Details |
|------|---------|
| Package manager | `yay` (AUR helper), installed automatically if missing |
| Shell & terminal | fish, starship, ghostty, tmux (with TPM), zoxide, fzf |
| Editor | Neovim (Lazy + Mason), tree-sitter-cli, ripgrep, fd |
| CLI tools | bat, eza, yazi, lazygit, btop, jq, gitleaks, uv, nodejs/npm |
| Desktop | KDE helpers (`kio-admin`, `partitionmanager`), VLC, Noto and JetBrains Mono Nerd fonts |
| Flatpaks | Spotify, Discord, Google Chrome (user-level install) |
| Dotfiles | [frankenfr/dotfiles](https://github.com/frankenfr/dotfiles) linked with GNU Stow |

The exact package lists live in [`packages.conf`](packages.conf).

## Requirements

- A working Arch or CachyOS install with a normal user that has `sudo` rights
- Internet access
- `git` (everything else is installed by the scripts)

## Installation

Clone the repo and run the scripts in order:

```bash
git clone <your-repo-url> ~/supplement-arch
cd ~/supplement-arch

./run.sh 2>&1 | tee ~/install.log
./dotfiles-setup.sh
./install-tpm.sh
```

Then start a fresh fish session and open Neovim once:

```bash
exec fish
nvim    # wait for Lazy and Mason to finish, quit, then start again
```

Optionally make fish your login shell, then log out and back in:

```bash
chsh -s /usr/bin/fish
```

**Log out and back in once** after the run so the Flatpak apps show up in the KDE application menu.

### Development-only install

To install only the system utilities and development tools (no desktop, media, fonts, services or flatpaks):

```bash
./run.sh --dev-only
```

## What each script does

| Script | Purpose |
|--------|---------|
| `run.sh` | Main entry point. Updates the system, installs `yay`, installs every package group from `packages.conf`, enables services, then installs flatpaks. |
| `utils.sh` | Helper functions. `install_packages` validates package names, skips what is already installed and installs the rest via `yay`. |
| `packages.conf` | Package groups (`SYSTEM_UTILS`, `DEV_TOOLS`, `DESKTOP`, `MEDIA`, `FONTS`, ...) and the `SERVICES` to enable. This is the file to edit to customise the setup. |
| `install-flatpaks.sh` | Adds the Flathub remote and installs the apps listed in `FLATPAKS`. Safe to re-run. |
| `dotfiles-setup.sh` | Clones the dotfiles repo to `~/dotfiles`, backs up conflicting files, and links each package with `stow --no-folding`. |
| `install-tpm.sh` | Installs the Tmux Plugin Manager and the plugins configured in your `tmux.conf`. |

## Dotfiles

`dotfiles-setup.sh` links these Stow packages from `~/dotfiles`: `fish`, `git`, `nvim`, `tmux`, `gnupg`, `fontconfig`, `ghostty`, `starship`, `yazi` and `zsh`. Packages that don't exist in the repo are skipped.

- Links are created with `--no-folding`, so only individual files are linked and directories stay real.
- `~/.gnupg` is created with mode `700` before stowing, so gpg doesn't complain about unsafe permissions.
- Existing files that would conflict (for example the default `~/.config/fish/config.fish` shipped by CachyOS) are moved to a timestamped folder under `~/dotfiles-backup/` instead of being overwritten.
- The repo's pre-commit hook (gitleaks) is activated with `git config core.hooksPath .githooks`.

To use your own dotfiles, change `REPO_URL` and `PACKAGES` at the top of `dotfiles-setup.sh`.

## Customising

- **Packages:** edit the arrays in `packages.conf`. Names can be official repo or AUR packages.
- **Flatpaks:** edit the `FLATPAKS` array in `install-flatpaks.sh`, using Flathub app IDs.
- **Services:** add systemd units to `SERVICES` in `packages.conf` (the default enables `sddm`).
- **tmux prefix:** `install-tpm.sh` doesn't depend on your prefix key, so no changes are needed there.

## Verifying the setup

Check that Neovim is healthy:

```bash
nvim --headless "+checkhealth" "+w! /tmp/checkhealth.txt" +qa
grep -nE 'ERROR|WARNING' /tmp/checkhealth.txt
```

No output means no errors or warnings.

Confirm that the dotfiles are linked and the hook is active:

```bash
ls -l ~/.config/nvim ~/.config/fish/config.fish
git -C ~/dotfiles config core.hooksPath    # should print .githooks
```

## Troubleshooting

**`stow` reports conflicts.** A real file already exists where a symlink should go. `dotfiles-setup.sh` backs these up automatically. If you run `stow` by hand, move the offending file away first.

**Flatpak apps are missing from the menu.** Log out and back in so the session picks up the Flatpak export paths.

**`bsdtar: Failed to set default locale` during flatpak installs.** Harmless. It appears when no locale is generated for the session and does not affect the installation.

**A script stops halfway.** Scripts are safe to re-run. Already installed packages, remotes and flatpaks are skipped.

## Credits

Based on the Arch setup scripts from [typecraft](https://github.com/typecraft-dev), modified for Arch/CachyOS, KDE Plasma and fish.

