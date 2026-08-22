# Keep this file fast: every zsh process, including scripts, reads it.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/bin"
  "$HOME/.bun/bin"
  "$HOME/go/bin"
  $path
)
export PATH

# One executable wrapper avoids space-containing values such as "code --wait".
export EDITOR="$HOME/.local/bin/editor"
export VISUAL="$EDITOR"
export GIT_EDITOR="$EDITOR"
export GH_EDITOR="$EDITOR"
export FCEDIT="$EDITOR"
export SUDO_EDITOR="$EDITOR"
export KUBE_EDITOR="$EDITOR"
