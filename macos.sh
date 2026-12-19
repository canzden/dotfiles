#!/usr/bin/env bash
# macOS settings carried over from my personal Mac.
# Log out and back in afterwards so the keyboard settings apply.
set -euo pipefail

# Keyboard: fast key repeat, and holding a key repeats it instead of
# showing the accent popup (so hjkl work in nvim)
defaults write -g InitialKeyRepeat -int 15
defaults write -g KeyRepeat -int 2
defaults write -g ApplePressAndHoldEnabled -bool false

# Typing: no autocorrect, auto-capitalisation or double-space period
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false

# Trackpad speed
defaults write -g com.apple.trackpad.scaling -float 0.875

# Finder: list view, path bar, new windows open the home folder
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder NewWindowTarget -string PfHm
defaults write com.apple.finder NewWindowTargetPath -string "file://$HOME/"

# Dock icon size
defaults write com.apple.dock tilesize -int 46

# Rectangle shortcuts and settings. Quit it first so it doesn't write
# over them, then start it again.
killall Rectangle 2>/dev/null || true
defaults import com.knollsoft.Rectangle "$(cd "$(dirname "$0")" && pwd)/macos/rectangle.plist"
open -a Rectangle 2>/dev/null || true

killall Finder Dock 2>/dev/null || true
echo "Done. Log out and back in for the keyboard settings to apply."
echo "Caps Lock -> Escape: System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys (set it per keyboard)."
