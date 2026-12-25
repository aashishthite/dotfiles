#!/bin/sh

set -eu

case "${1:-}" in
  "") keyboard=false ;;
  --keyboard) keyboard=true ;;
  -h|--help)
    printf 'Usage: set-defaults.sh [--keyboard]\n'
    printf 'Apply Finder and typing preferences. --keyboard also enables faster key repeat.\n'
    exit 0
    ;;
  *)
    printf 'Usage: set-defaults.sh [--keyboard]\n' >&2
    exit 1
    ;;
esac

if [ "$#" -gt 1 ]; then
  printf 'Usage: set-defaults.sh [--keyboard]\n' >&2
  exit 1
fi

if [ "$(uname -s)" != Darwin ]; then
  printf 'These preferences require macOS.\n' >&2
  exit 1
fi

defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Show the ~/Library folder.
chflags nohidden "$HOME/Library"

defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Opting in disables the accented-character picker.
if "$keyboard"; then
  defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
  defaults write NSGlobalDomain KeyRepeat -int 2
fi

printf 'Preferences applied. Reopen Finder windows and apps; some settings may require logging out.\n'
