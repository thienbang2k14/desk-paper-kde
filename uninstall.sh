#!/usr/bin/env bash
# Desk Paper — removes the files install.sh put in your home directory.
# Switch to another Plasma style / colour scheme / icon theme in System Settings FIRST, and
# remove the Desk Paper panels (right-click a panel -> Show Panel Configuration -> Remove Panel).
set -euo pipefail
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
targets=(
  "$DATA/plasma/desktoptheme/DeskPaper"
  "$DATA/plasma/plasmoids/local.deskpaper.led"
  "$DATA/color-schemes/DeskPaper.colors"
  "$DATA/color-schemes/DeskPaperDark.colors"
  "$DATA/wallpapers/DeskPaper"
  "$DATA/icons/DeskPaper"
  "$DATA/applications/desk-theme-toggle.desktop"
  "$HOME/.local/bin/desk-theme"
  "$CONF/desk-theme"
  "$CONF/ghostty/themes/desk-paper"
  "$CONF/ghostty/themes/desk-paper-dark"
  "$CONF/ghostty/titlebar-desk.css"
  "$CONF/ghostty/titlebar-desk-dark.css"
  "$CONF/ghostty/desk/ruled.png"
  "$CONF/ghostty/desk/ruled-dark.png"
  "$CONF/ghostty/desk-paper.config.example"
  "$DATA/konsole/DeskPaper.colorscheme"
  "$DATA/konsole/DeskPaperDark.colorscheme"
  "$DATA/konsole/Desk Paper.profile"
  "$DATA/konsole/Desk Paper Dark.profile"
  "$DATA/konsole/desk"
  "$HOME/.p10k-desk-paper.zsh"
)
echo "This will delete:"
for t in "${targets[@]}"; do [ -e "$t" ] || [ -L "$t" ] && echo "  $t"; done
read -r -p "Continue? [y/N] " ok
[ "$ok" = y ] || [ "$ok" = Y ] || { echo "Nothing removed."; exit 0; }
for t in "${targets[@]}"; do [ -e "$t" ] || [ -L "$t" ] && rm -rf -- "$t"; done
echo "Removed. The DSEG fonts in $DATA/fonts/DSEG were left in place."
echo "If you installed the login screen, remove it with: sudo ./sddm/install.sh remove"
echo "Pick another default profile in Konsole (Settings -> Manage Profiles) if it was Desk Paper."
echo "Also remove the Desk Paper lines from ~/.config/ghostty/config and ~/.zshrc if you added them."
