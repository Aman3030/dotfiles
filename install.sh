#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
timestamp=$(date +%Y%m%d-%H%M%S)

backup_and_link() {
  source_path=$1
  target_path=$2
  target_parent=$(dirname -- "$target_path")
  mkdir -p "$target_parent"

  if [ -L "$target_path" ] && [ "$(readlink "$target_path")" = "$source_path" ]; then
    printf 'ok      %s\n' "$target_path"
    return
  fi

  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    backup_path="${target_path}.backup-${timestamp}"
    mv "$target_path" "$backup_path"
    printf 'backup  %s -> %s\n' "$target_path" "$backup_path"
  fi

  ln -s "$source_path" "$target_path"
  printf 'linked  %s -> %s\n' "$target_path" "$source_path"
}

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required. Install it from https://brew.sh and rerun this script." >&2
  exit 1
fi

echo "Installing declared packages (already-installed packages are left alone)..."
brew bundle check --file="$repo_dir/Brewfile" >/dev/null 2>&1 ||
  brew bundle install --file="$repo_dir/Brewfile" --no-upgrade

backup_and_link "$repo_dir/zsh/.zshenv" "$HOME/.zshenv"
backup_and_link "$repo_dir/zsh/.zprofile" "$HOME/.zprofile"
backup_and_link "$repo_dir/zsh/.zshrc" "$HOME/.zshrc"
backup_and_link "$repo_dir/tmux/.tmux.conf" "$HOME/.tmux.conf"
backup_and_link "$repo_dir/config/starship.toml" "$HOME/.config/starship.toml"
backup_and_link "$repo_dir/config/mise/config.toml" "$HOME/.config/mise/config.toml"

mkdir -p "$HOME/.config/zsh"
if [ ! -e "$HOME/.config/zsh/local.zsh" ]; then
  cp "$repo_dir/config/zsh/local.zsh.example" "$HOME/.config/zsh/local.zsh"
  echo "created $HOME/.config/zsh/local.zsh"
fi

dynamic_profiles="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
backup_and_link "$repo_dir/iterm2/Productive.json" "$dynamic_profiles/Productive.json"

if [ "${1:-}" = "--apply-macos-defaults" ]; then
  "$repo_dir/macos/apply-iterm-defaults.sh"
else
  echo "Skipped global iTerm2 defaults; use: ./install.sh --apply-macos-defaults"
fi

echo "Done. Open a new iTerm2 window, or run: exec zsh"
