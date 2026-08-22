#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ "$(uname -s)" != Darwin ]; then
  echo "This Brewfile and iTerm2 setup currently target macOS." >&2
  exit 1
fi

if ! /usr/bin/xcode-select -p >/dev/null 2>&1; then
  echo "Apple Command Line Tools are required. Starting their installer..."
  /usr/bin/xcode-select --install || true
  echo "Finish that installation, then rerun ./bootstrap.sh." >&2
  exit 1
fi

if [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ]; then
  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c \
    "$(/usr/bin/curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

exec "$repo_dir/install.sh" "$@"
