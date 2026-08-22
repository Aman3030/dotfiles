#!/bin/sh
set -eu

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

failed=0
for command_name in zsh git stow starship fzf zoxide eza bat fd rg delta direnv tmux mise; do
  if command -v "$command_name" >/dev/null 2>&1; then
    printf 'ok       %s\n' "$command_name"
  else
    printf 'missing  %s\n' "$command_name"
    failed=1
  fi
done

printf '\nManaged links:\n'
for target in \
  "$HOME/.zshrc" \
  "$HOME/.config/starship.toml" \
  "$HOME/Library/Application Support/iTerm2/DynamicProfiles/Productive.json"
do
  if [ -L "$target" ] && [ -e "$target" ]; then
    printf 'ok       %s\n' "$target"
  else
    printf 'broken   %s\n' "$target"
    failed=1
  fi
done

printf '\nShell startup (five interactive launches):\n'
for run in 1 2 3 4 5; do
  /usr/bin/time -p env TERM="${TERM:-xterm-256color}" zsh -i -c exit 2>&1 |
    awk -v n="$run" '/^real / { printf "run %s: %ss\n", n, $2 }'
done
exit "$failed"
