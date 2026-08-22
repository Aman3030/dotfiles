#!/bin/sh
set -eu

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

failed=0
for command_name in zsh git stow starship fzf zoxide eza bat fd rg delta direnv tmux mise code editor; do
  if command -v "$command_name" >/dev/null 2>&1; then
    printf 'ok       %s\n' "$command_name"
  else
    printf 'missing  %s\n' "$command_name"
    failed=1
  fi
done

if [ "$(git config --get core.pager 2>/dev/null || true)" = delta ]; then
  printf 'ok       Git Delta defaults\n'
else
  printf 'missing  managed Git include (rerun bootstrap)\n'
  failed=1
fi

printf '\nManaged runtimes:\n'
for runtime_command in node python; do
  if runtime_version=$(mise exec -- "$runtime_command" --version 2>/dev/null); then
    printf 'ok       %s\n' "$runtime_version"
  else
    printf 'missing  %s (run: mise install)\n' "$runtime_command"
    failed=1
  fi
done

printf '\nManaged links:\n'
for target in \
  "$HOME/.zshrc" \
  "$HOME/.config/starship.toml" \
  "$HOME/.config/git/config" \
  "$HOME/.local/bin/editor" \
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
