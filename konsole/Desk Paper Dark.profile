# Desk Paper Dark: Konsole profile. desk-theme switches open sessions between "Desk Paper" and
# "Desk Paper Dark" and makes the matching one the default.
# Ruled lines: the tile is 24 px tall, so a text row must be 24 px too. MesloLGS NF at 12 pt
# with LineSpacing below gives that on this setup; with another font or size, change
# LineSpacing (or remake the tile, see README "Ruled paper"). TerminalMargin is 32, which
# is 8 mod 24 like Ghostty's window-padding-y, and puts the text just right of the red margin.
[General]
Name=Desk Paper Dark
Parent=FALLBACK/
TerminalMargin=32
TerminalCenter=false
# Marks sessions started on a Desk Paper profile, so desk-theme can find them (Konsole only
# reports a session's profile over D-Bus after it was changed over D-Bus).
Environment=TERM=xterm-256color,COLORTERM=truecolor,DESK_PAPER_KONSOLE=1

[Appearance]
ColorScheme=DeskPaperDark
Font=MesloLGS NF,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
LineSpacing=3
UseFontLineChararacters=false

[Cursor Options]
CursorShape=1
UseCustomCursorColor=true
CustomCursorColor=217,168,96
CustomCursorTextColor=29,24,20

[Scrolling]
ScrollBarPosition=2
