#!/bin/sh

mkdir -p ~/Developer/Prefix/bin ~/Developer/Source

# Use 24-hour clock
defaults write NSGlobalDomain AppleICUForce12HourTime -bool false
defaults write NSGlobalDomain AppleICUForce24HourTime -bool true

# Auto-switch between light & dark mode
defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool true

# Disable wallpaper tinting in window backgrounds.
defaults write NSGlobalDomain AppleReduceDesktopTinting -bool true

# Configure dock appearance/behavior
defaults write com.apple.dock orientation -string left
defaults write com.apple.dock tilesize -int 44
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

# Get rid of slow animations
defaults write com.apple.Accessibility ReduceMotionEnabled -bool true
defaults write com.apple.universalaccess reduceMotion -bool true

# Use faster key repeat
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain KeyRepeat -int 2

# Disable press & hold
defaults write -g ApplePressAndHoldEnabled 0

# Disable force click
defaults write NSGlobalDomain com.apple.trackpad.forceClick -bool false

# Use silent clicking
defaults write com.apple.AppleMultitouchTrackpad FirstClickThreshold -int 0
defaults write com.apple.AppleMultitouchTrackpad SecondClickThreshold -int 0

# Show hard drives, etc. on the desktop
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Genreal Finder stuff
defaults write com.apple.finder ShowPathbar -bool YES
defaults write com.apple.finder ShowStatusBar -bool YES
defaults write com.apple.finder QuitMenuItem -bool YES

# Remove delay to grab the path in Finder window titles
defaults write NSGlobalDomain NSToolbarTitleViewRolloverDelay -float 0

# Show all extensions, don't warn on change
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Search in the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string SCcf

# Default to plaintext documents in TextEdit
defaults write com.apple.TextEdit "RichText" -bool "false"

# Enable the developer menu in Safari
defaults write com.apple.Safari.SandboxBroker ShowDevelopMenu -bool true

# Don't open files upon download completion
defaults write com.apple.Safari AutoOpenSafeDownloads -bool false
