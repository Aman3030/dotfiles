# Productive, reproducible macOS terminal

This repository configures a fast zsh environment, tmux, development CLI tools,
and an iTerm2 dynamic profile. GNU Stow owns the home-directory links, Homebrew
Bundle owns package installation, and a small macOS script owns global iTerm2
preferences.

## Install on a new Mac

Install Apple's command-line tools and Homebrew, then:

```sh
git clone <your-repository-url> ~/Developer/dotfiles
cd ~/Developer/dotfiles
./install.sh --apply-macos-defaults
```

The installer is idempotent. Before the first Stow operation it backs up a
conflicting file or link with a `.pre-stow-<timestamp>` suffix. It invokes Stow
with `--no-folding`, so shared directories such as `~/.config` remain real
directories containing file-level links.

Fully quit and reopen iTerm2 after the first install, then select the
**Productive** profile. Dynamic profiles cannot be made the default through
iTerm2's ordinary static preference, so that selection remains machine-local.

## Runtime versions and local configuration

`mise` recognizes `.nvmrc` and `.python-version` files. Install preferred global
runtimes with:

```sh
mise use --global node@lts python@latest
```

The existing NVM installation is lazy-loaded by the first `node`, `npm`, `npx`,
`corepack`, or `nvm` command. Keep API keys, work aliases, and machine-specific
settings in `~/.config/zsh/local.zsh`; Stow deliberately does not manage it.

## Stow operations

```sh
make dry-run  # preview link changes
make restow   # refresh links after adding or moving managed files
make unstow   # remove only links owned by these packages
make doctor   # verify tools, links, and startup time
make check    # static validation
```

The Stow packages are independent:

- `zsh`: `.zshenv`, `.zprofile`, and `.zshrc`
- `tmux`: `.tmux.conf`
- `starship`: `~/.config/starship.toml`
- `mise`: `~/.config/mise/config.toml`
- `iterm2`: the Productive dynamic profile

To add another managed application, create `packages/<name>/` and mirror its
path relative to `$HOME`, then add the package name to `STOW_PACKAGES` in the
Makefile and `stow_packages` in `install.sh`.

## Everyday shortcuts

- `Ctrl-R`: fuzzy command history; `Ctrl-T`: fuzzy file insertion.
- `Alt-C`: fuzzy directory change; `z <fragment>`: frecency directory jump.
- `Ctrl-X Ctrl-E`: edit the current command in `$EDITOR`.
- `Cmd-D` / `Cmd-Shift-D`: split iTerm2 vertically / horizontally.
- `Cmd-Option-Arrow`: move among iTerm2 panes.
- `Cmd-Shift-Enter`: maximize or restore the active pane.
- `Ctrl-A` is the tmux prefix; `Ctrl-A r` reloads tmux configuration.

Useful familiar commands are enhanced interactively: `ls` uses eza, `cat` uses
bat, and `top` uses btop. Prefix one with `command` when the system implementation
is required.
