# Productive, reproducible macOS terminal

This repo configures a fast zsh environment and an iTerm2 dynamic profile without
checking secrets or machine-specific paths into Git. The installer is idempotent
and backs up an existing target before replacing it with a symlink.

## Install on a new Mac

Install Apple's command-line tools and Homebrew, then:

```sh
git clone <your-repository-url> ~/Developer/dotfiles
cd ~/Developer/dotfiles
./install.sh --apply-macos-defaults
```

The flag applies the small set of global iTerm2 preferences in
`macos/apply-iterm-defaults.sh`. Omit it if you want to inspect those preferences
first. Fully quit and reopen iTerm2 after the first install, then select the
**Productive** profile. iTerm2 does not allow a dynamic profile to be made the
default through its ordinary static preference, so this one choice remains local.

The setup uses `mise` for Node and Python so runtimes do not slow every shell
startup. Install your preferred global runtimes once:

```sh
mise use --global node@lts python@latest
```

`mise` also recognizes existing `.nvmrc` and `.python-version` files. Keep API
keys, work aliases, and computer-specific settings in `~/.config/zsh/local.zsh`.
Your existing NVM installation remains available by running `nvm`; it is loaded
only on demand and can be removed from the Brewfile after projects are migrated.

## Everyday shortcuts

- `Ctrl-R`: fuzzy command history; `Ctrl-T`: fuzzy file insertion.
- `Alt-C`: fuzzy directory change; `z <fragment>`: frecency-based directory jump.
- `Ctrl-X Ctrl-E`: edit the current command in `$EDITOR`.
- `Cmd-D` / `Cmd-Shift-D`: split iTerm2 vertically / horizontally.
- `Cmd-Option-Arrow`: move among iTerm2 panes.
- `Cmd-Shift-Enter`: maximize or restore the active pane.
- `Ctrl-A` is the tmux prefix; `Ctrl-A r` reloads tmux configuration.

Useful replacements are installed but retain familiar commands: `ls` uses eza,
`cat` uses bat, `find` uses fd, and `top` uses btop. Prefix a command with
`command` (for example, `command find`) when you need the system implementation.

## Maintain and verify

```sh
brew bundle check --file Brewfile
make check
make doctor
```

Commit changes to this directory and push them to a private or public dotfiles
repository. Do not commit `~/.config/zsh/local.zsh` or any credential files.

To refresh dependencies deliberately, edit `Brewfile`, run `brew bundle`, test,
and commit the change. Homebrew declaratively restores the package set; Git pins
the configuration itself.

## What changed from the previous shell

The previous `.zshrc` initialized fzf and completion twice, eagerly initialized
NVM and pyenv, embedded `/opt/homebrew` and `/Users/aman` paths, and depended on
an untracked Oh My Zsh/Powerlevel10k installation. This setup initializes each
feature once, supports both Mac architectures, and makes every required component
explicit in the repo.
