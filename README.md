# supplement-arch

Post-install scripts that turn a fresh **Arch Linux** or **CachyOS** (KDE Plasma) install into a ready-to-use development desktop: packages, flatpaks, dotfiles, tmux plugins and a configured Neovim.

Derived from [Typecraft's Crucible](https://github.com/typecraft-dev/crucible) (an Arch + GNOME setup tool) and adapted for Arch + KDE Plasma + fish.

Tested on a fresh install of:

- Arch Linux (KDE Plasma)
- CachyOS (KDE Plasma)

## What you get

| Area | Details |
|------|---------|
| Package manager | `yay` (AUR helper), installed automatically if missing |
| Shell and terminal | fish, starship, ghostty, alacritty, tmux (with TPM), zoxide, fzf |
| Editor | Neovim with lazy.nvim, tree-sitter-cli, ripgrep, fd |
| CLI tools | bat, eza, yazi, lazygit, btop, jq, asciinema, gitleaks, github-cli, uv, nodejs/npm |
| Network tools | nmap, tcpdump, openbsd-netcat, traceroute, iperf3, OpenVPN (with NetworkManager support), wireguard-tools |
| Desktop | KDE helpers (`kio-admin`, `partitionmanager`), VLC, Noto and JetBrains Mono Nerd fonts |
| Flatpaks | Spotify, Discord, Google Chrome (user-level install) |
| Dotfiles | [frankenfr/dotfiles](https://github.com/frankenfr/dotfiles), linked with GNU Stow |

The exact package lists live in [`packages.conf`](packages.conf).

## Requirements

- A working Arch or CachyOS install with a normal user that has `sudo` rights
- Internet access
- `git` (everything else is installed by the scripts)

## Installation

Clone the repo and run the three scripts in order:

```bash
git clone https://github.com/frankenfr/supplement-arch.git ~/supplement-arch
cd ~/supplement-arch

./run.sh 2>&1 | tee ~/install.log
./dotfiles-setup.sh
./install-tpm.sh
```

Then start a fresh fish session and open Neovim once:

```bash
exec fish
nvim    # wait until Lazy finishes, quit, then start again
```

Optionally log in to GitHub and install the GitHub CLI extensions ([gh-secure](https://github.com/GitHubSecurityLab/gh-secure)):

```bash
gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --web
./install-gh-extensions.sh
```

Optionally make fish your login shell:

```bash
chsh -s /usr/bin/fish
```

**Log out and back in once** after the run, so the Flatpak apps show up in the KDE application menu.

### Development-only install

To install only the system utilities, development tools and network tools (no desktop packages, media, fonts, services or flatpaks):

```bash
./run.sh --dev-only
```
## Demo

Fresh CachyOS VM, running `run.sh`:

[![run.sh installing packages and flatpaks](docs/demo/supplement-arch-install.gif)](https://asciinema.org/a/4xvFLGhDExtEVBdr)

Then `dotfiles-setup.sh` and `install-tpm.sh`:

[![dotfiles-setup.sh linking the dotfiles with stow](docs/demo/supplement-arch-dotfiles.gif)](https://asciinema.org/a/ivgsnHTGIDGDHdVU)

*Click an animation to open the interactive player.* The recordings are also in `docs/demo/` as `.cast` files, for example: `asciinema play docs/demo/supplement-arch-install.cast`


## What each script does

| Script | Purpose |
|--------|---------|
| `run.sh` | Main entry point. Updates the system, installs `yay`, installs every package group from `packages.conf`, enables services and installs flatpaks. |
| `utils.sh` | Helper functions. `install_packages` validates package names, skips what is already installed and installs the rest through `yay`. |
| `packages.conf` | Package groups (`SYSTEM_UTILS`, `DEV_TOOLS`, `NETWORK_TOOLS`, `DESKTOP`, `MEDIA`, `FONTS`, ...) and the `SERVICES` to enable. Edit this file to customise the setup. |
| `install-flatpaks.sh` | Adds the Flathub remote and installs the apps in `FLATPAKS`. Safe to re-run. |
| `dotfiles-setup.sh` | Clones the dotfiles repo to `~/dotfiles`, backs up conflicting files and links each package with `stow --no-folding`. |
| `install-tpm.sh` | Installs the Tmux Plugin Manager and the plugins listed in your `tmux.conf`. Does not depend on your prefix key. |
| `install-gh-extensions.sh` | Installs the GitHub CLI extensions listed in `EXTENSIONS`. Needs `gh auth login` first. Safe to re-run. |

## Dotfiles

`dotfiles-setup.sh` links the Stow packages listed in its `PACKAGES` array (fish, git, nvim, tmux, gnupg, fontconfig, ghostty, alacritty, starship, yazi, asciinema). Packages that don't exist in the repo are skipped. See the [dotfiles README](https://github.com/frankenfr/dotfiles#readme) for what each package contains.

- Links are created with `--no-folding`, so only individual files are linked and directories stay real.
- Anyone else using these dotfiles should change the name, email and signing key in `git/.gitconfig`, or leave `git` out of `PACKAGES`. Commits are GPG-signed, so they fail on a machine without the key.
- `~/.gnupg` is created with mode `700` before stowing, so gpg doesn't complain about unsafe permissions.
- Existing files that would conflict (for example the default `~/.config/fish/config.fish` that CachyOS ships) are moved to a timestamped folder under `~/dotfiles-backup/` instead of being overwritten.
- The pre-commit hook of the dotfiles repo (gitleaks) is activated with `git config core.hooksPath .githooks`. The script also turns it on for this repo and, through `~/.config/git/my-projects.inc`, for every repo in the folder that `git/.gitconfig` includes that file for.

To use your own dotfiles, change `REPO_URL` and `PACKAGES` at the top of `dotfiles-setup.sh`.

### Personal files that are not in the repo

Some configuration is deliberately kept out of version control. You create these files by hand if you want them:

- `~/.config/fish/secrets.fish`: tokens, API settings and other secrets
- `~/.tmux.local.conf`: per-machine tmux settings
- `~/.config/nvim/lua/local.lua`: per-machine Neovim settings

All three are optional and are skipped silently when they don't exist.

## Customising

- **Packages:** edit the arrays in `packages.conf`. Names can be official repo or AUR packages.
- **Flatpaks:** edit the `FLATPAKS` array in `install-flatpaks.sh`, using Flathub app IDs.
- **Services:** add systemd units to `SERVICES` in `packages.conf` (the default is `sddm`). Units that aren't installed are skipped, and `sddm` is left alone when another display manager, such as Plasma Login Manager on newer CachyOS installs, is already enabled.
- **Dotfiles:** change `REPO_URL` and `PACKAGES` in `dotfiles-setup.sh`.

## Optional dependencies

The scripts don't install these. Add the ones you want to `packages.conf`.

| Package | Needed for |
|---------|------------|
| `yaml-language-server` | YAML completion and diagnostics in Neovim |
| `marksman` | Markdown completion and diagnostics in Neovim |
| `ansible-language-server`, `ansible-lint` | Ansible support in Neovim (the language server is in the AUR) |
| `7zip` | creating most archive types with yazi's compress plugin |
| `vlc-plugin-ffmpeg` | H.264 and H.265 playback in VLC |
| `git-delta` | nicer git diffs, after enabling `pager = delta` in `.gitconfig` |
| `bind` | the `mydig2` DNS lookup function in the fish config (provides `dig`) |
| `docker` | the docker helper functions in the fish config |

## Verifying the setup

Check that Neovim is healthy:

```bash
nvim --headless "+checkhealth" "+w! /tmp/checkhealth.txt" +qa
grep -nE 'ERROR|WARNING' /tmp/checkhealth.txt
```

Optional tools such as `luarocks` or `pynvim` may show up as warnings. Errors need a closer look.

Confirm that the dotfiles are linked and the hook is active:

```bash
ls -l ~/.config/nvim/ ~/.config/fish/config.fish
git -C ~/dotfiles config core.hooksPath    # should print .githooks
```

## Troubleshooting

**`stow` reports conflicts.** A real file already exists where a symlink should go. `dotfiles-setup.sh` backs these up automatically. If you run `stow` by hand, move the offending file away first.

**Flatpak apps are missing from the menu.** Log out and back in, so the session picks up the Flatpak export paths.

**`bsdtar: Failed to set default locale` during flatpak installs.** Harmless. It appears when no locale is generated for the session and does not affect the installation.

**A script stops halfway.** The scripts are safe to re-run. Already installed packages, remotes and flatpaks are skipped.

**Upgrading a machine that used an older version of the dotfiles.** If `~/.config/init.lua` or `~/.config/lua` exist as dangling links, remove them, then run `git pull` in `~/dotfiles` and `stow --no-folding -R nvim`. Neovim reads its config from `~/.config/nvim/`.

## Credits

Based on [Typecraft's Crucible](https://github.com/typecraft-dev/crucible), modified for Arch/CachyOS, KDE Plasma and fish.

## License

[MIT](LICENSE). The parts based on Crucible are published under MIT with permission from Typecraft, given on his Discord server on 19 December 2026.
