#!/bin/sh
# Desk Paper — the SDDM login screen (optional; the only part that needs root).
#   sudo ./sddm/install.sh           install it; shows at the next logout or restart
#   sudo ./sddm/install.sh remove    go back to the screen you had
# It is Breeze's login screen, copied from your system, with the wooden desk behind it and
# Desk Paper's colours, by day or by night as the desktop was left. Nothing outside the
# paths listed below is touched.
set -eu
src=$(cd "$(dirname "$0")" && pwd)
repo=$(dirname "$src")
D=${DESTDIR:-}                     # staging root, for packaging and tests

# who the desk belongs to: the person who ran sudo / pkexec, else whoever owns this folder
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then owner=$SUDO_USER
elif [ -n "${PKEXEC_UID:-}" ]; then owner=$(getent passwd "$PKEXEC_UID" | cut -d: -f1)
else owner=$(stat -c %U "$src"); fi
home=$(getent passwd "$owner" | cut -d: -f6)
sddmhome=$(getent passwd sddm | cut -d: -f6)
[ -n "$sddmhome" ] || { echo "no 'sddm' user on this system: is SDDM your login manager?" >&2; exit 1; }

breeze=/usr/share/sddm/themes/breeze
theme=$D/usr/share/sddm/themes/desk-paper
state=/usr/local/share/desk-paper-login   # the day / night part, which desk-theme rewrites
login=$D$state
conf=$D/etc/sddm.conf.d/10-desk-paper.conf
face=$D/usr/share/sddm/faces/$owner.face.icon
plasma=$D/usr/share/plasma/desktoptheme/desk-paper-login
colours=$D$sddmhome/.config/kdeglobals
plasmarc=$D$sddmhome/.config/plasmarc
[ "$(id -u)" = 0 ] || { echo "run with sudo" >&2; exit 1; }

if [ "${1:-}" = remove ]; then
  # the picture beside the name goes only if this script made it
  [ -f "$theme/.face-by-desk-paper" ] && rm -f "$face"
  rm -rf "$theme" "$plasma"
  rm -f "$conf"
  for f in "$colours" "$plasmarc"; do
    if [ -f "$f.before-desk-paper" ]; then mv -f "$f.before-desk-paper" "$f"; else rm -f "$f"; fi
  done
  echo "Desk Paper login screen removed. $login is left in place; delete it if you like."
  exit 0
fi

[ -f "$breeze/Main.qml" ] || { echo "Breeze's SDDM theme was not found in $breeze (package: sddm-theme-breeze, or plasma-workspace)" >&2; exit 1; }

# 1. the theme: Breeze's screen as your system ships it, with our settings
install -d "$theme/faces"
install -m 644 "$breeze"/*.qml "$breeze"/*.svg "$theme/"
[ -f "$breeze/faces/.face.icon" ] && install -m 644 "$breeze/faces/.face.icon" "$theme/faces/.face.icon"
install -m 644 "$src/theme.conf" "$src/metadata.desktop" "$theme/"

# 2. the part that changes with day and night: the picture of the desk and the colours, in
#    a folder that belongs to you, so the desk-theme command can rewrite them without root
grp=$(id -gn "$owner")
install -d -o "$owner" -g "$grp" "$login"
mode=$(cat "$home/.config/desk-theme/mode" 2>/dev/null || echo light)
if [ "$mode" = dark ]; then wall=wood-desk-night.jpg; scheme=DeskPaperDark; icons=breeze-dark
else                        wall=wood-desk.jpg;       scheme=DeskPaper;     icons=breeze; fi
install -m 644 -o "$owner" -g "$grp" "$repo/wallpapers/DeskPaper/$wall" "$login/background.jpg"
install -m 644 -o "$owner" -g "$grp" "$repo/color-schemes/$scheme.colors" "$login/colors"
{ cat "$repo/color-schemes/$scheme.colors"; printf '\n[Icons]\nTheme=%s\n' "$icons"; } > "$login/kdeglobals"
chown "$owner:$grp" "$login/kdeglobals"; chmod 644 "$login/kdeglobals"

# 3. the greeter's colours: it runs as the sddm user and reads that user's settings, which
#    become a link to the file above. What was there is kept, unless it was ours already.
install -d -o sddm -g sddm "$D$sddmhome/.config"
if [ -f "$colours" ] && [ ! -L "$colours" ] && [ ! -f "$colours.before-desk-paper" ] &&
   ! grep -q '^ColorScheme=DeskPaper' "$colours"; then cp -p "$colours" "$colours.before-desk-paper"; fi
ln -sfn "$state/kdeglobals" "$colours"

# 4. the shapes the greeter draws its fields with take their colours from the Plasma style,
#    and the stock one is Breeze blue: a style that is only a set of colours (every shape
#    falls back to the stock one) puts the focus ring in amber. Its colours are a link too.
install -d "$plasma"
ln -sfn "$state/colors" "$plasma/colors"
install -m 644 "$src/plasma-theme/metadata.json" "$plasma/metadata.json"
[ -f "$plasmarc" ] && [ ! -f "$plasmarc.before-desk-paper" ] && cp -p "$plasmarc" "$plasmarc.before-desk-paper"
printf '[Theme]\nname=desk-paper-login\n' > "$plasmarc"
chown sddm:sddm "$plasmarc"; chmod 644 "$plasmarc"

# 5. a picture beside the name, if you have none there: a paper disc with your initial
#    (SDDM usually cannot read the one in your home folder). Yours is never replaced.
if [ ! -e "$face" ] && command -v rsvg-convert >/dev/null 2>&1; then
  initial=$(printf %s "$owner" | cut -c1 | tr '[:lower:]' '[:upper:]')
  install -d "$(dirname "$face")"
  sed "s/@INITIAL@/$initial/" "$src/face.svg.in" | rsvg-convert -f png -o "$face"
  chmod 644 "$face"
  : > "$theme/.face-by-desk-paper"
  chmod 644 "$theme/.face-by-desk-paper"
fi

# 6. make it the theme
install -d "$(dirname "$conf")"
printf '[Theme]\nCurrent=desk-paper\n' > "$conf"
chmod 644 "$conf"
echo "Desk Paper login screen installed. It shows at the next logout or restart."
