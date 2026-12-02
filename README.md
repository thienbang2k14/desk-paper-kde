# Desk Paper

A KDE Plasma 6 look built around one idea: **paper on a wooden desk**. Windows are sheets of
warm paper, the top bar is a row of red-LED instruments standing on the desk, the dock is an
oak tray lined with felt, and the terminal is a ruled notebook page. One command (or one key)
turns the lamp down and switches everything to a matching night look.

*Tiếng Việt: [README.vi.md](README.vi.md)*

![Top bar](docs/screenshots/top-bar.png)
![Dock](docs/screenshots/dock.png)

| Day | Night |
| --- | --- |
| ![Desktop, day](docs/screenshots/desktop-day.png) | ![Desktop, night](docs/screenshots/desktop-night.png) |
| ![Ghostty, day](docs/screenshots/ghostty-day.png) | ![Ghostty, night](docs/screenshots/ghostty-night.png) |
| ![Login screen, day](docs/screenshots/login-day.png) | ![Login screen, night](docs/screenshots/login-night.png) |

The colour app icons in the screenshots are [MacTahoe](https://github.com/vinceliuice/MacTahoe-icon-theme),
which is optional and not part of this repository.

## What is in the box

| Part | What it does |
| --- | --- |
| **Colour schemes** `DeskPaper`, `DeskPaperDark` | Paper / lamplight colours for Qt and KDE apps, window frames and (through Breeze GTK) GTK apps |
| **Plasma style** `DeskPaper` | Oak-and-felt dock, transparent top bar, brass task indicators, LED-red menu hover |
| **Widget** `Desk LED Display` | One widget with several modes: LED clock, CPU / RAM / GPU / network meters, the dark "island" housings behind other widgets, and the day / night key |
| **Wallpapers** | The same procedurally drawn wooden desk, by day and by lamplight |
| **Icon theme** `DeskPaper` | A thin wrapper: MacTahoe colour icons if you have them, Breeze line icons for everything symbolic (they recolour for both paper windows and the dark bar) |
| **`desk-theme`** | Switches colours, wallpaper and terminal between day and night |
| **Login screen** *(optional)* | The same desk and colours on the SDDM login screen, following day and night |
| **Ghostty theme** *(optional)* | Ruled notebook page, day and night, switching live with the desktop |
| **Konsole profiles** *(optional)* | The same ruled page and inks for KDE's own terminal, switched by `desk-theme` |
| **powerlevel10k overlay** *(optional)* | Prompt colours as inks, following day / night |

## Requirements

- KDE Plasma **6** (developed on Plasma 6.3, Wayland, Debian 13). Plasma 5 is not supported.
- `bash`, and the tools Plasma already ships (`plasma-apply-colorscheme`, `kwriteconfig6`, ...).
- `qdbus6` (also packaged as `qdbus-qt6`) for `--layout`.
- Optional: `curl` + `unzip` (the installer downloads the [DSEG](https://github.com/keshikan/DSEG)
  LED fonts), ImageMagick (`magick`, for the launcher icon), the Breeze icon theme,
  [MacTahoe icons](https://github.com/vinceliuice/MacTahoe-icon-theme),
  a recent [Ghostty](https://ghostty.org), [powerlevel10k](https://github.com/romkatv/powerlevel10k).

Debian / Ubuntu: `sudo apt install qt6-tools-dev-tools imagemagick curl unzip breeze-icon-theme`
Fedora: `sudo dnf install qt6-qttools ImageMagick curl unzip breeze-icon-theme`
Arch: `sudo pacman -S qt6-tools imagemagick curl unzip breeze-icons`

## Install

```sh
git clone https://github.com/thienbang2k14/desk-paper-kde.git
cd desk-paper-kde
./install.sh            # copies the files into your home; changes nothing on screen
./install.sh --apply    # switch colours, Plasma style, icons, wallpaper, window buttons
./install.sh --layout   # add the top bar and the dock
```

Or everything at once, including the Ghostty, Konsole and zsh parts: `./install.sh --all`.

Nothing needs root and nothing outside your home directory is touched.

| Option | Effect |
| --- | --- |
| *(none)* | Install files only |
| `--apply` | Apply colour scheme, Plasma style, icon theme, wallpaper; window buttons on the left, thin borders |
| `--layout` | Add the Desk Paper top bar and dock. Running it again replaces the Desk Paper bar and dock it made before (the dock keeps your pinned apps). **Your other panels are kept** — remove the ones you no longer want (right-click → *Show Panel Configuration* → *Remove Panel*) |
| `--ghostty` | Install the Ghostty themes. Your `config` is not edited; copy the lines from `~/.config/ghostty/desk-paper.config.example` |
| `--konsole` | Install the Konsole profiles `Desk Paper` / `Desk Paper Dark` and their colour schemes, and make the one for the current mode Konsole's default profile |
| `--zsh` | Install `~/.p10k-desk-paper.zsh`. Your `.zshrc` is not edited; the installer prints the one line to add |
| `--no-fonts` | Skip downloading the DSEG fonts |
| `--all` | `--apply --layout --ghostty --konsole --zsh` |

After `--apply`, log out and in once so every app picks up the icon theme.

### Login screen (optional, needs root)

```sh
sudo ./sddm/install.sh           # undo with: sudo ./sddm/install.sh remove
```

For SDDM only. It puts the wooden desk and Desk Paper's colours on Breeze's login screen,
which it copies from your system, and it shows at the next logout or restart. The screen
follows day and night: `desk-theme` updates its picture and its colours, so you log in to
the look you left. If SDDM has no picture for you, a paper disc with your initial is made;
an existing one is never replaced.

This is the one part that writes outside your home directory:
`/usr/share/sddm/themes/desk-paper`, `/usr/share/plasma/desktoptheme/desk-paper-login`,
`/usr/share/sddm/faces/<you>.face.icon`, `/etc/sddm.conf.d/10-desk-paper.conf`,
`/usr/local/share/desk-paper-login`, and `kdeglobals` and `plasmarc` in the `sddm` user's
`.config` (earlier copies are kept and put back by `remove`).

`/usr/local/share/desk-paper-login` holds the picture and the colours and belongs to the
user who ran `sudo`, which is how `desk-theme` can change them without root. The `sddm`
user's `kdeglobals` is a link to a file in it, so whoever owns that folder decides the
login screen's colours.

## Day and night

```sh
desk-theme toggle     # or: desk-theme light | dark | status
```

- **Key:** `Meta+Shift+T`
- **Top bar:** the sun / moon key at the right end
- **Clock popup:** the `NIGHT` key above the calendar

What follows the switch: the colour scheme (so Qt, KDE and Breeze-GTK apps and window frames),
the wallpaper, Ghostty (through the desktop's "prefer dark" setting, as do browsers and other
apps that honour it), Konsole sessions on a Desk Paper profile, and the zsh prompt at its next line. The top bar and dock are dark
instruments in both modes and do not change.

A Ghostty window that was already open when you first installed the theme needs one config
reload (`Ctrl+Shift+,`) before it follows the switch.

### Notes on the night look

The night palette is not an inversion of the day one. It follows the usual dark-theme guidance:

- No pure black. Surfaces are warm charcoal browns (`#1d1814` content, `#2a231d` window,
  `#3a3027` buttons); raised surfaces are lighter rather than shadowed
  ([Material dark theme](https://m2.material.io/design/color/dark-theme)).
- No pure white text. Body text is cream `#e6d9bf` (about 11–13:1 on the surfaces); secondary
  text stays above 4.5:1 (WCAG AA).
- Accents are lighter and less saturated: brass goes from `#a8783a` to `#d9a860`; reds, greens
  and blues become pastels so they do not vibrate against a dark page.
- Research does not show dark mode to be better for reading — light mode tends to win for
  small text ([NN/g](https://www.nngroup.com/articles/dark-mode/)) — so day is the default and
  night is a choice.

## Customising

**GPU meters.** The stats display finds the GPUs itself: a machine with only an integrated
GPU gets one meter, `GPU`; one with two gets `GPU0` / `GPU1`. A GPU whose driver reports no
usage figure to KDE's system monitor gets no meter. To rename them, edit
`plasma/plasmoids/local.deskpaper.led/contents/ui/main.qml` (search for `GPU0`). To hide them
all, change the default of `showGpu` to `false` in `contents/config/main.xml` (the widget has
no settings page yet). Then re-run `./install.sh` and restart Plasma:
`systemctl --user restart plasma-plasmashell`.

**Widget modes.** `mode` is one of `clock`, `stats`, `island` (a housing drawn under the next
`span` widgets), `gap`, `night`. `plasma/layout.js` shows how the bar is assembled from them.

**Dock and menu art.** The SVGs in `plasma/desktoptheme/DeskPaper/widgets/` are generated:

```sh
cd plasma/desktoptheme/DeskPaper
python3 src/make-dock.py /tmp          # panel-background.svg, tasks.svg (needs rsvg-convert, magick)
python3 src/make-menubaritem.py /tmp   # menubaritem.svg
```

Colours and sizes are the constants at the top of each script. Bump `Version` in
`metadata.json` after a change so Plasma drops its cache, then re-run `./install.sh`.

**Ruled paper (Ghostty).** The line tile is 24 px tall, one text row at `font-size = 13` and
`adjust-cell-height = 12%` on a scale-1 screen. For another row height `H`:

```sh
magick -size 4000x$H xc:none -fill '#b9c9d6' -draw "rectangle 0,5 3999,5" \
       -fill '#dea096' -draw "rectangle 22,0 22,$((H-1))" ruled.png        # night: #2b3540 / #5c2f29
```

**Ruled paper (Konsole).** The Konsole profiles use the same 24 px tile. `MesloLGS NF` at 12 pt
is 21 px tall, so the profiles add `LineSpacing=3`; `TerminalMargin=32` (8 mod 24, like
Ghostty's top padding) keeps the rules just above each row and the text right of the red margin.
With another font or size, change `LineSpacing` in `konsole/*.profile` so a row is 24 px again,
or make a new tile. Konsole draws the tile in device pixels, so on a scaled screen remake it at
the scaled row height.

**Panel sizes.** `plasma/layout.js` uses a 56 px bar and a 65 px dock (logical pixels), tuned on a
4K screen at 200 %. Change `height` there, or in each panel's edit mode.

## Known limits

- Tested on one setup (Debian 13, Plasma 6.3.6, Wayland). Other distributions and Plasma 6
  versions should work but are unverified; reports are welcome.
- The clock is centred only while the widgets on each side fit; on narrow screens it shifts.
- The island housings find their neighbours by walking the panel's item tree; a future Plasma
  release could change that tree.
- GTK apps follow the colours through Breeze GTK. With another GTK theme they only get the
  light / dark preference.
- X11 sessions are untested.

## Uninstall

Switch to another Plasma style, colour scheme and icon theme in System Settings, remove the two
panels, then:

```sh
./uninstall.sh
```

## Credits

- Look inspired by the paper-and-wood style of the DEsk desktop.
- LED digits: [DSEG](https://github.com/keshikan/DSEG) by keshikan (SIL OFL 1.1), downloaded by the installer.
- Icons: [Breeze](https://invent.kde.org/frameworks/breeze-icons) (KDE) and, optionally,
  [MacTahoe](https://github.com/vinceliuice/MacTahoe-icon-theme) by vinceliuice. Neither is redistributed here.
- The launcher icon is made on your machine from your distribution's own logo.
- Terminal font in the screenshots: Monaspace Radon ([Nerd Fonts](https://www.nerdfonts.com) build).

## License

[MIT](LICENSE). Wallpapers and other artwork in this repository were generated for it and are
under the same license.
