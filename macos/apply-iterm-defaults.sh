#!/bin/sh
set -eu

domain=com.googlecode.iterm2

# Stable global preferences. Profile-specific settings live in Productive.json.
defaults write "$domain" CopySelection -bool true
defaults write "$domain" DimInactiveSplitPanes -bool true
defaults write "$domain" DimOnlyText -bool true
defaults write "$domain" SplitPaneDimmingAmount -float 0.15
defaults write "$domain" ShowFullScreenTabBar -bool true
defaults write "$domain" UseLionStyleFullscreen -bool true
defaults write "$domain" QuitWhenAllWindowsClosed -bool false

echo "Applied iTerm2 defaults. Fully quit and reopen iTerm2 to reload them."
