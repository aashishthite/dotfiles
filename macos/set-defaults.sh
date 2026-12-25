#!/bin/sh

set -eu

case "${1:-}" in
  "") ;;
  -h|--help)
    printf 'Usage: set-defaults.sh\n'
    printf 'Apply Finder, typing, keyboard-repeat, screenshot, and trackpad preferences.\n'
    exit 0
    ;;
  *)
    printf 'Usage: set-defaults.sh\n' >&2
    exit 1
    ;;
esac

if [ "$#" -gt 1 ]; then
  printf 'Usage: set-defaults.sh\n' >&2
  exit 1
fi

if [ "$(uname -s)" != Darwin ]; then
  printf 'These preferences require macOS.\n' >&2
  exit 1
fi

# Open Finder windows in list view.
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
# Show filename extensions, including for known file types.
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
# Show the current folder's hierarchy at the bottom of Finder windows.
defaults write com.apple.finder ShowPathbar -bool true
# Show item counts and available disk space in Finder windows.
defaults write com.apple.finder ShowStatusBar -bool true
# Keep folders above files when sorting Finder items by name.
defaults write com.apple.finder _FXSortFoldersFirst -bool true
# Start Finder searches in the current folder instead of the entire Mac.
defaults write com.apple.finder FXDefaultSearchScope -string SCcf
# Keep Spaces in a stable order instead of rearranging them by recent use.
defaults write com.apple.dock mru-spaces -bool false

# Show the ~/Library folder.
chflags nohidden "$HOME/Library"

# Show mounted external drives on the Desktop.
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
# Show mounted removable media on the Desktop.
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Keep typed quotes straight instead of replacing them with typographic quotes.
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
# Keep typed hyphens instead of replacing them with typographic dashes.
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Repeat held keys instead of opening the accented-character picker.
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
# Use a fast key-repeat interval; lower values repeat faster.
defaults write NSGlobalDomain KeyRepeat -int 2

# Enable tap to click on the built-in trackpad.
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
# Enable tap to click on Bluetooth trackpads.
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
# Enable tap-to-click behavior for this Mac.
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
# Enable secondary clicking on the built-in trackpad.
defaults write com.apple.AppleMultitouchTrackpad TrackpadRightClick -bool true
# Use the bottom-right corner for secondary clicking on the built-in trackpad.
defaults write com.apple.AppleMultitouchTrackpad TrackpadCornerSecondaryClick -int 2
# Enable secondary clicking on Bluetooth trackpads.
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true
# Use the bottom-right corner for secondary clicking on Bluetooth trackpads.
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
# Enable secondary clicking for this Mac.
defaults -currentHost write NSGlobalDomain com.apple.trackpad.enableSecondaryClick -bool true
# Select bottom-right corner clicking for this Mac.
defaults -currentHost write NSGlobalDomain com.apple.trackpad.trackpadCornerClickBehavior -int 1

# Create the screenshot destination without changing existing contents.
mkdir -p "$HOME/screenshots"
# Save screenshots as JPEG images instead of PNG images.
defaults write com.apple.screencapture type -string jpg
# Save screenshots in ~/screenshots rather than on the Desktop.
defaults write com.apple.screencapture location -string "$HOME/screenshots"
# Reload screenshot preferences for the current user without restarting other users' processes.
killall -u "$(id -un)" SystemUIServer || true

printf 'Preferences applied. Reopen Finder windows and apps; some settings may require logging out.\n'
