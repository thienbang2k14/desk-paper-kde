#!/usr/bin/env bash
# Desk Paper — installer. Everything goes into your home directory; nothing needs root.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
DSEG_URL="https://github.com/keshikan/DSEG/releases/download/v0.46/fonts-DSEG_v046.zip"

APPLY=0 LAYOUT=0 GHOSTTY=0 KONSOLE=0 ZSH=0 FONTS=1
usage() {
  cat <<USAGE
Usage: ./install.sh [options]

With no options the files are installed and nothing on your desktop changes.

  --apply      switch to the Desk Paper colours, Plasma style, icons and wallpaper
  --layout     add the Desk Paper top bar and dock (replaces an earlier Desk Paper pair;
               other panels are kept)
  --ghostty    install the Ghostty themes (your Ghostty config is not edited)
  --konsole    install the Konsole profiles and colour schemes, and make Desk Paper
               Konsole's default profile
  --zsh        install the powerlevel10k colour overlay (your .zshrc is not edited)
  --no-fonts   do not download the DSEG LED fonts
  --all        --apply --layout --ghostty --konsole --zsh
  -h, --help   this text
USAGE
}
for a in "$@"; do
  case "$a" in
    --apply) APPLY=1 ;; --layout) LAYOUT=1 ;; --ghostty) GHOSTTY=1 ;; --konsole) KONSOLE=1 ;; --zsh) ZSH=1 ;;
    --no-fonts) FONTS=0 ;; --all) APPLY=1 LAYOUT=1 GHOSTTY=1 KONSOLE=1 ZSH=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $a" >&2; usage >&2; exit 2 ;;
  esac
done

say()  { printf '\033[1m==>\033[0m %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf '\033[33m!!\033[0m  %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

QDBUS=""
for q in qdbus6 qdbus-qt6 qdbus; do have "$q" && { QDBUS=$q; break; }; done

# ---- checks -----------------------------------------------------------------------
if have plasmashell; then
  ver=$(plasmashell --version 2>/dev/null | grep -o '[0-9][0-9.]*' | head -1)
  case "$ver" in 6.*) ;; *) warn "Plasma $ver found; Desk Paper is made for Plasma 6." ;; esac
else
  warn "plasmashell not found. Desk Paper is a KDE Plasma 6 theme; installing the files anyway."
fi

# ---- files ------------------------------------------------------------------------
say "Plasma style, LED widget, colour schemes, wallpapers"
T="$DATA/plasma/desktoptheme/DeskPaper"
mkdir -p "$T" "$DATA/plasma/plasmoids" "$DATA/color-schemes" "$DATA/wallpapers" "$BIN" "$DATA/applications"
cp -r "$HERE/plasma/desktoptheme/DeskPaper/." "$T/"
for v in solid translucent opaque; do      # Plasma looks in these first; all the same art
  mkdir -p "$T/$v/widgets"; cp "$T/widgets/"*.svg "$T/$v/widgets/"
done
mkdir -p "$DATA/plasma/plasmoids/local.deskpaper.led"
cp -r "$HERE/plasma/plasmoids/local.deskpaper.led/." "$DATA/plasma/plasmoids/local.deskpaper.led/"
cp "$HERE/color-schemes/"*.colors "$DATA/color-schemes/"
cp -r "$HERE/wallpapers/DeskPaper" "$DATA/wallpapers/"

say "desk-theme command and its launcher"
install -m 755 "$HERE/bin/desk-theme" "$BIN/desk-theme"
sed "s|@HOME@|$HOME|g" "$HERE/applications/desk-theme-toggle.desktop.in" > "$DATA/applications/desk-theme-toggle.desktop"
mkdir -p "$CONF/desk-theme"
[ -f "$CONF/desk-theme/mode" ] || echo light > "$CONF/desk-theme/mode"
case ":$PATH:" in *":$BIN:"*) ;; *) warn "$BIN is not in your PATH; add it to use the desk-theme command." ;; esac

say "Icon theme"
I="$DATA/icons/DeskPaper"; mkdir -p "$I/override"
cp "$HERE/icons/DeskPaper/index.theme" "$I/"
BREEZE=""; for d in /usr/share/icons/breeze "$DATA/icons/breeze"; do [ -d "$d" ] && { BREEZE=$d; break; }; done
MAC="";    for d in "$DATA/icons/MacTahoe" /usr/share/icons/MacTahoe; do [ -d "$d" ] && { MAC=$d; break; }; done
if [ -n "$BREEZE" ]; then
  ln -sfn "$BREEZE" "$I/b"
  [ -f "$BREEZE/preferences/32/preferences-system-bluetooth-symbolic.svg" ] &&
    ln -sfn "$BREEZE/preferences/32/preferences-system-bluetooth-symbolic.svg" "$I/override/preferences-system-bluetooth.svg"
  # MacTahoe files these action icons under apps/ as colour pictures, which
  # would win over the Breeze line icons used by the menu and toolbars.
  for n in system-suspend-hibernate system-hibernate system-switch-user system-lock-screen debug-run tools-check-spelling; do
    [ -f "$BREEZE/actions/22/$n.svg" ] && ln -sfn "$BREEZE/actions/22/$n.svg" "$I/override/$n.svg"
  done
else
  warn "Breeze icons not found; install your distro's breeze-icon-theme package."
fi
if [ -n "$MAC" ]; then
  for d in apps categories devices mimes places preferences; do [ -d "$MAC/$d" ] && ln -sfn "$MAC/$d" "$I/$d"; done
  note "colour app icons: MacTahoe ($MAC)"
else
  note "MacTahoe icons not found: app icons stay Breeze. Install MacTahoe and re-run for the look in the screenshots."
fi

say "Launcher icon"
KICK="$T/kickoff.png"; LOGO=""
if have magick; then
  name=$(. /etc/os-release 2>/dev/null; echo "${LOGO:-}")
  for c in /usr/share/icons/vendor/scalable/emblems/emblem-vendor.svg \
           ${name:+/usr/share/icons/hicolor/scalable/apps/$name.svg /usr/share/pixmaps/$name.svg /usr/share/pixmaps/$name.png} \
           /usr/share/pixmaps/distributor-logo.svg /usr/share/pixmaps/distributor-logo.png; do
    [ -e "$c" ] && { LOGO=$c; break; }
  done
  if [ -n "$LOGO" ] && magick -background none -density 900 "$LOGO" -resize 132x132 -gravity center -extent 256x256 \
        -channel RGB -fill '#ff4a2e' -colorize 100 +channel "$KICK" 2>/dev/null; then
    note "made from $LOGO, tinted LED red"
  else KICK="start-here-kde-symbolic"; note "no distro logo found; using the Plasma icon"; fi
else
  KICK="start-here-kde-symbolic"; note "ImageMagick not installed; using the Plasma icon"
fi

if [ "$FONTS" = 1 ]; then
  say "DSEG fonts (the LED digits)"
  if fc-list 2>/dev/null | grep -q 'DSEG7 Classic'; then note "already installed"
  elif have curl && have unzip; then
    tmp=$(mktemp -d)
    if curl -fsSL "$DSEG_URL" -o "$tmp/dseg.zip" && unzip -q "$tmp/dseg.zip" -d "$tmp/x"; then
      mkdir -p "$DATA/fonts/DSEG"
      find "$tmp/x" \( -name 'DSEG7Classic-*.ttf' -o -name 'DSEG14Classic-*.ttf' \) -exec cp {} "$DATA/fonts/DSEG/" \;
      fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
      note "installed to $DATA/fonts/DSEG (SIL Open Font License, by keshikan)"
    else warn "download failed; get DSEG7 Classic and DSEG14 Classic from https://github.com/keshikan/DSEG"; fi
    rm -rf "$tmp"
  else warn "curl/unzip missing; get DSEG7 Classic and DSEG14 Classic from https://github.com/keshikan/DSEG"; fi
fi

if [ "$GHOSTTY" = 1 ]; then
  say "Ghostty themes"
  G="$CONF/ghostty"; mkdir -p "$G/themes" "$G/desk"
  for f in desk-paper desk-paper-dark; do sed "s|@GHOSTTY_DIR@|$G|g" "$HERE/ghostty/themes/$f" > "$G/themes/$f"; done
  cp "$HERE/ghostty/desk/"*.png "$G/desk/"
  cp "$HERE/ghostty/titlebar-desk.css" "$HERE/ghostty/titlebar-desk-dark.css" "$G/"
  cp "$HERE/ghostty/config.example" "$G/desk-paper.config.example"
  note "now add the lines from $G/desk-paper.config.example to $G/config"
fi

if [ "$KONSOLE" = 1 ]; then
  say "Konsole profiles"
  K="$DATA/konsole"; mkdir -p "$K/desk"
  for f in "$HERE/konsole/"*.colorscheme; do sed "s|@KONSOLE_DIR@|$K|g" "$f" > "$K/$(basename "$f")"; done
  cp "$HERE/konsole/"*.profile "$K/"
  cp "$HERE/ghostty/desk/"*.png "$K/desk/"
  if [ "$(cat "$CONF/desk-theme/mode")" = dark ]; then kp="Desk Paper Dark"; else kp="Desk Paper"; fi
  if have kwriteconfig6; then
    kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "$kp.profile"
    note "default profile: $kp (new Konsole windows); open ones: Settings -> Switch Profile"
  fi
  fc-list : family 2>/dev/null | grep 'MesloLGS NF' >/dev/null ||
    note "the profiles use the MesloLGS NF font (from powerlevel10k); set another in the profile if you like"
fi

if [ "$ZSH" = 1 ]; then
  say "powerlevel10k overlay"
  cp "$HERE/zsh/p10k-desk-paper.zsh" "$HOME/.p10k-desk-paper.zsh"
  note "add this line to ~/.zshrc, AFTER the line that sources ~/.p10k.zsh:"
  note '  [[ -f ~/.p10k-desk-paper.zsh ]] && source ~/.p10k-desk-paper.zsh'
fi

have kbuildsycoca6 && kbuildsycoca6 >/dev/null 2>&1 || true

# ---- desktop changes --------------------------------------------------------------
if [ "$APPLY" = 1 ]; then
  say "Applying the look"
  have plasma-apply-desktoptheme && plasma-apply-desktoptheme DeskPaper >/dev/null 2>&1 || warn "could not set the Plasma style"
  if have kwriteconfig6; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme DeskPaper
    # macOS-like window buttons on the left, thin borders (Breeze decoration, recoloured by the scheme)
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight ""
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Tiny
    [ -n "$QDBUS" ] && "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  fi
  "$BIN/desk-theme" "$(cat "$CONF/desk-theme/mode")" >/dev/null || warn "could not apply colours / wallpaper"
  note "icons change fully after you log out and in again"
fi

if [ "$LAYOUT" = 1 ]; then
  say "Adding the top bar and the dock"
  if [ -z "$QDBUS" ]; then warn "qdbus6 not found (package: qt6-tools / qdbus-qt6); skipping the layout"
  else
    js=$(sed "s|@KICKOFF_ICON@|$KICK|g" "$HERE/plasma/layout.js")
    if ids=$("$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$js"); then
      note "created panels: $ids — an earlier Desk Paper bar and dock were replaced; other panels are still there"
    else warn "Plasma refused the layout script"; fi
  fi
fi

# Meta+Shift+T (best effort: the key is also listed in the launcher's .desktop file)
if have gdbus; then
  gdbus call --session --dest org.kde.kglobalaccel --object-path /kglobalaccel \
    --method org.kde.KGlobalAccel.getComponent desk-theme-toggle.desktop >/dev/null 2>&1 &&
  gdbus call --session --dest org.kde.kglobalaccel --object-path /kglobalaccel \
    --method org.kde.KGlobalAccel.setForeignShortcutKeys \
    "['desk-theme-toggle.desktop','_launch','Desk Theme: Day / Night','Launch']" "[([301989972,0,0,0],)]" >/dev/null 2>&1 || true
fi

say "Done."
[ "$APPLY" = 1 ] || note "Nothing on your desktop was changed. Run ./install.sh --apply (and --layout) when you are ready."
note "Login screen (SDDM, optional, needs root):  sudo ./sddm/install.sh"
note "Switch day / night:  desk-theme toggle   (or Meta+Shift+T, or the sun/moon key on the top bar)"
