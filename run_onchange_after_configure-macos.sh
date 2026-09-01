#!/bin/bash

# Only run on macOS
if [ "$(uname)" != "Darwin" ]; then
    exit 0
fi

echo "=================================================="
echo "🍎 Applying macOS System Preferences..."
echo "=================================================="

# Close any open System Settings / Preferences panes
osascript -e 'tell application "System Preferences" to quit' 2>/dev/null || true
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

###############################################################################
# Keyboard & Input                                                            #
###############################################################################
# Disable press-and-hold for keys in favor of key repeat (crucial for Vim/IdeaVim hjkl)
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Set a blazingly fast keyboard repeat rate
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Enable full keyboard access for all controls (e.g. enable Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Disable auto-correct & smart quotes/dashes
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

###############################################################################
# Finder                                                                      #
###############################################################################
# Show filename extensions by default
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Show path bar at the bottom of Finder
defaults write com.apple.finder ShowPathbar -bool true

# When performing a search, search the current folder by default (SCcf)
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Avoid creating .DS_Store files on network and USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Use list view in all Finder windows by default
# Four-letter codes for the view modes: `icnv` (icon), `clmv` (column), `glyv` (gallery), `Nlsv` (list)
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

###############################################################################
# Dock & Mission Control                                                      #
###############################################################################
# Automatically hide and show the Dock
defaults write com.apple.dock autohide -bool true

# Speed up Dock show/hide animation
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.4

# Don’t automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Don't show recent applications in Dock
defaults write com.apple.dock show-recents -bool false

###############################################################################
# iTerm2                                                                      #
###############################################################################
# Specify the preferences directory
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/.config/iterm2"
# Tell iTerm2 to use the custom preferences in the directory
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true

###############################################################################
# McBopomofo (小麥注音輸入法)                                                    #
###############################################################################
# 使用水平候選字視窗
defaults write org.openvanilla.inputmethod.McBopomofo UseHorizontalCandidateList -bool true
# 候選字字體大小
defaults write org.openvanilla.inputmethod.McBopomofo CandidateListTextSize -int 16
# 空白鍵選字
defaults write org.openvanilla.inputmethod.McBopomofo ChooseCandidateUsingSpaceKey -bool true
# Esc 清空輸入緩衝區
defaults write org.openvanilla.inputmethod.McBopomofo EscToCleanInputBuffer -bool true
# 選字鍵 (123456789)
defaults write org.openvanilla.inputmethod.McBopomofo CandidateKeys -string "123456789"
# 選字後游標後移
defaults write org.openvanilla.inputmethod.McBopomofo MoveCursorAfterSelectingCandidate -bool true
# Shift+Enter 送出
defaults write org.openvanilla.inputmethod.McBopomofo ShiftEnterEnabled -bool true
# 游標後詞組作為候選
defaults write org.openvanilla.inputmethod.McBopomofo SelectPhraseAfterCursorAsCandidate -bool true

###############################################################################
# Restart affected apps                                                      #
###############################################################################
for app in "Finder" "Dock"; do
    killall "${app}" >/dev/null 2>&1 || true
done

echo "✅ macOS System Preferences configured successfully."
