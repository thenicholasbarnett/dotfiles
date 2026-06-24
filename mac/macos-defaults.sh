#!/bin/bash
# macos-defaults.sh — set macOS system preferences
# Run manually: ./mac/macos-defaults.sh
# Requires a restart of affected apps (or logout/login) to take effect.

set -e

SCREENSHOT_DIR="$HOME/Pictures/screenshots"

echo "Setting macOS defaults..."

# ── Screenshots ────────────────────────────────────────────────────────────
mkdir -p "$SCREENSHOT_DIR"
defaults write com.apple.screencapture location "$SCREENSHOT_DIR"
defaults write com.apple.screencapture name ""
defaults write com.apple.screencapture include-date -bool true
echo "  Screenshots → $SCREENSHOT_DIR"

# ── Keyboard ───────────────────────────────────────────────────────────────
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
echo "  Key repeat → fast"

# ── Finder ─────────────────────────────────────────────────────────────────
defaults write com.apple.finder AppleShowAllExtensions -bool true
echo "  Finder → show all file extensions"

# ── Restart affected services ──────────────────────────────────────────────
killall SystemUIServer 2>/dev/null || true
echo ""
echo "Done! Some changes may require logout/login."
