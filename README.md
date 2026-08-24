# Productive, reproducible macOS terminal

This repository configures a fast zsh environment, tmux, development CLI tools,
and an iTerm2 dynamic profile. GNU Stow owns the home-directory links, Homebrew
Bundle owns package installation, and a small macOS script owns global iTerm2
preferences.

## Install on a new Mac

Clone the repository and run one command:

```sh
git clone <your-repository-url> ~/Developer/dotfiles
cd ~/Developer/dotfiles
./bootstrap.sh
```

`bootstrap.sh` verifies Apple's Command Line Tools, installs Homebrew when it is
missing, and then performs the complete setup. If Command Line Tools are absent,
macOS shows its installer; finish it and rerun the same command.

The installer is idempotent. Before the first Stow operation it backs up a
conflicting file or link with a `.pre-stow-<timestamp>` suffix. It invokes Stow
with `--no-folding`, so shared directories such as `~/.config` remain real
directories containing file-level links.

The complete install performs all of the following in one run:

- installs every formula, cask, and font in `Brewfile` without upgrading
  unrelated software;
- creates Stow-managed links for zsh, tmux, Starship, mise, Git, and iTerm2;
- configures Starship with the Catppuccin Powerline preset and installs the
  Meslo Nerd Font glyphs it requires;
- includes the managed Git defaults from your existing `~/.gitconfig` without
  replacing identity, signing, or editor settings;
- installs pinned Node `24.17.0` and Python `3.14.7` runtimes with mise;
- creates the untracked machine-local zsh file if it is missing;
- applies global iTerm2 defaults and installs the Productive dynamic profile.

Fully quit and reopen iTerm2 after the first install, then select the
**Productive** profile. Dynamic profiles cannot be made the default through
iTerm2's ordinary static preference, so that selection remains machine-local.

## Runtime versions and local configuration

Node and Python are pinned in the managed mise configuration and installed by
the bootstrap. `mise` also recognizes project `.nvmrc` and `.python-version`
files. Update the pins deliberately by editing:

`packages/mise/.config/mise/config.toml`.

Project `.nvmrc` files are handled by mise, so NVM is not needed on new
machines. Keep API keys, work aliases, and machine-specific settings in
`~/.config/zsh/local.zsh`; Stow deliberately does not manage it.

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
- `git`: Delta paging, navigable diffs, moved-line coloring, and `zdiff3`
  conflicts; VS Code editing; identity and signing remain machine-local
- `iterm2`: the Productive dynamic profile

To add another managed application, create `packages/<name>/` and mirror its
path relative to `$HOME`, then add the package name to `STOW_PACKAGES` in the
Makefile and `stow_packages` in `install.sh`.

## Everyday shortcuts

- `Ctrl-R`: fuzzy command history; `Ctrl-T`: fuzzy file insertion.
- `Alt-C`: fuzzy directory change; `z <fragment>`: frecency directory jump.
- `Ctrl-X Ctrl-E`: edit the current command in `$EDITOR`.
- `v <path>`: open a file or directory with `code --wait`.
- `Cmd-D` / `Cmd-Shift-D`: split iTerm2 vertically / horizontally.
- `Cmd-Option-Arrow`: move among iTerm2 panes.
- `Cmd-Shift-Enter`: maximize or restore the active pane.
- `Ctrl-A` is the tmux prefix; `Ctrl-A r` reloads tmux configuration.

Useful familiar commands are enhanced interactively: `ls` uses eza, `cat` uses
bat, and `top` uses btop. Prefix one with `command` when the system implementation
is required.

The Starship prompt uses the official Catppuccin Powerline preset. Its icons
depend on the Brew-managed Meslo Nerd Font and the Productive iTerm2 profile.
If icons render as boxes after bootstrapping a new Mac, fully quit iTerm2 and
select the Productive profile so `MesloLGS-NF-Regular` becomes active.
