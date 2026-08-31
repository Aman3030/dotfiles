[[ -o interactive ]] || return

# ---------- history ----------
mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_CACHE_HOME/zsh"
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt EXTENDED_HISTORY HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS
setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS INC_APPEND_HISTORY_TIME
unsetopt BEEP

# ---------- completion ----------
autoload -Uz compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' use-cache true
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/completion"
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
compinit -C -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

# ---------- editing and navigation ----------
bindkey -e
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

export PAGER='less -FRX'
export LESS='-R --mouse'
export CLICOLOR=1

# ---------- tools ----------
command -v fzf >/dev/null && source <(fzf --zsh)
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"

# iTerm2 marks, command status, and working-directory reporting.
[[ -r "$HOME/.iterm2_shell_integration.zsh" ]] &&
  source "$HOME/.iterm2_shell_integration.zsh"

# Keep secrets, employer config, and machine-specific paths out of Git.
[[ -r "$XDG_CONFIG_HOME/zsh/local.zsh" ]] && source "$XDG_CONFIG_HOME/zsh/local.zsh"

# Autosuggestions should wrap widgets created by the integrations above.
# Prefer history, then fall back to Zsh's completion engine.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'

if [[ -n ${HOMEBREW_PREFIX:-} ]]; then
  [[ -r "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
    source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

  # Syntax highlighting must be sourced after all widgets and plugins.
  [[ -r "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
    source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# ---------- conveniences ----------
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias c='clear'
alias g='git'
alias gs='git status --short --branch'
alias lg='git log --graph --decorate --oneline --all'
alias v='code --wait'
alias reload='exec zsh'

command -v eza >/dev/null && alias ls='eza --group-directories-first --icons=auto'
command -v eza >/dev/null && alias ll='eza -lah --group-directories-first --icons=auto --git'
command -v eza >/dev/null && alias tree='eza --tree --group-directories-first --icons=auto'
command -v bat >/dev/null && alias cat='bat --paging=never --style=plain'
command -v fd >/dev/null && alias find='fd'
command -v btop >/dev/null && alias top='btop'

mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
croot() { cd -- "$(git rev-parse --show-toplevel 2>/dev/null)" || return; }
