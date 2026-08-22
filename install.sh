#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
timestamp=$(date +%Y%m%d-%H%M%S)
stow_packages="zsh tmux starship mise iterm2"
apply_defaults=false

for argument in "$@"; do
  case "$argument" in
    --apply-macos-defaults) apply_defaults=true ;;
    *) echo "Unknown argument: $argument" >&2; exit 2 ;;
  esac
done

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
else
  echo "Homebrew is required. Install it from https://brew.sh and rerun." >&2
  exit 1
fi

echo "Installing declared packages (already-installed packages are left alone)..."
brew bundle check --no-upgrade --file="$repo_dir/Brewfile" >/dev/null 2>&1 ||
  brew bundle install --file="$repo_dir/Brewfile" --no-upgrade

backup_conflict() {
  target_path=$1
  source_path=$2

  if [ -L "$target_path" ] && [ -e "$target_path" ] &&
    [ "$target_path" -ef "$source_path" ]; then
    return
  fi

  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    backup_path="${target_path}.pre-stow-${timestamp}"
    mv "$target_path" "$backup_path"
    printf 'backup  %s -> %s\n' "$target_path" "$backup_path"
  fi
}

# Back up files not already owned by the matching Stow package. This also
# handles dangling links left behind when a clone is moved.
backup_conflict "$HOME/.zshenv" "$repo_dir/packages/zsh/.zshenv"
backup_conflict "$HOME/.zprofile" "$repo_dir/packages/zsh/.zprofile"
backup_conflict "$HOME/.zshrc" "$repo_dir/packages/zsh/.zshrc"
backup_conflict "$HOME/.tmux.conf" "$repo_dir/packages/tmux/.tmux.conf"
backup_conflict "$HOME/.config/starship.toml" \
  "$repo_dir/packages/starship/.config/starship.toml"
backup_conflict "$HOME/.config/mise/config.toml" \
  "$repo_dir/packages/mise/.config/mise/config.toml"
backup_conflict \
  "$HOME/Library/Application Support/iTerm2/DynamicProfiles/Productive.json" \
  "$repo_dir/packages/iterm2/Library/Application Support/iTerm2/DynamicProfiles/Productive.json"

mkdir -p "$HOME/.config/zsh" "$HOME/.config/mise" \
  "$HOME/Library/Application Support/iTerm2/DynamicProfiles"
if [ ! -e "$HOME/.config/zsh/local.zsh" ]; then
  cp "$repo_dir/examples/local.zsh" "$HOME/.config/zsh/local.zsh"
  echo "created $HOME/.config/zsh/local.zsh"
fi

# Avoid folding shared directories such as ~/.config into package-level links.
stow --restow --no-folding --dir="$repo_dir/packages" --target="$HOME" \
  $stow_packages

if [ "$apply_defaults" = true ]; then
  "$repo_dir/macos/apply-iterm-defaults.sh"
else
  echo "Skipped global iTerm2 defaults; use: ./install.sh --apply-macos-defaults"
fi

echo "Stow installation complete. Open a new terminal or run: exec zsh"
