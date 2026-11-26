#!/usr/bin/env python3
"""Builds widgets/panel-background.svg and widgets/tasks.svg .
Dock (unprefixed + 'south-') = light oak tray with a dark felt-lined recess, rendered with
rsvg-convert and embedded as 9 PNG slices. 'north-' = fully transparent (top bar islands).
Usage: make-dock.py <workdir>"""
import os, sys, subprocess, base64
T = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
work = sys.argv[1]
S = 4                                   # px per logical unit
L, Tt, Bm, M = 15, 11, 17, 40           # left/right, top, bottom border, stretch part
W, H = L + M + L, Tt + M + Bm
tx, ty, tw, th, tr = 6, 2, W - 12, H - 10, 9       # tray body
rx, ry, rw, rh, rr = 11, 7, W - 22, H - 20, 5       # felt recess

art = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
<defs>
<filter id="blur" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="2.1"/></filter>
<filter id="soft" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="1.3"/></filter>
<linearGradient id="oak" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#ecc591"/><stop offset="0.07" stop-color="#d6a66c"/>
 <stop offset="0.5" stop-color="#c08a52"/><stop offset="0.92" stop-color="#a06c3b"/><stop offset="1" stop-color="#6f4623"/></linearGradient>
<linearGradient id="felt" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#1b241f"/><stop offset="0.5" stop-color="#233029"/><stop offset="1" stop-color="#2a3a31"/></linearGradient>
<clipPath id="rc"><rect x="{rx}" y="{ry}" width="{rw}" height="{rh}" rx="{rr}"/></clipPath>
</defs>
<rect x="{tx}" y="{ty+3.2}" width="{tw}" height="{th}" rx="{tr}" fill="#000" opacity="0.6" filter="url(#blur)"/>
<rect x="{tx}" y="{ty}" width="{tw}" height="{th}" rx="{tr}" fill="url(#oak)"/>
<rect x="{tx+.4}" y="{ty+.4}" width="{tw-.8}" height="{th-.8}" rx="{tr-.4}" fill="none" stroke="#4a2c12" stroke-opacity="0.55" stroke-width="0.8"/>
<rect x="{rx-.7}" y="{ry-.2}" width="{rw+1.4}" height="{rh+1.3}" rx="{rr+.7}" fill="#f6d9ab" opacity="0.55"/>
<rect x="{rx}" y="{ry}" width="{rw}" height="{rh}" rx="{rr}" fill="url(#felt)"/>
<g clip-path="url(#rc)"><rect x="{rx-3}" y="{ry-3}" width="{rw+6}" height="{rh+6}" rx="{rr+3}" fill="none" stroke="#000" stroke-opacity="0.75" stroke-width="6" filter="url(#soft)" transform="translate(0,1.4)"/></g>
<rect x="{rx}" y="{ry}" width="{rw}" height="{rh}" rx="{rr}" fill="none" stroke="#2a1708" stroke-width="0.7"/>
</svg>'''
open(f'{work}/dock-art.svg', 'w').write(art)
subprocess.run(['rsvg-convert', '-z', str(S), '-o', f'{work}/dock-art.png', f'{work}/dock-art.svg'], check=True)

pieces = {'topleft': (0, 0, L, Tt), 'top': (L, 0, M, Tt), 'topright': (L + M, 0, L, Tt),
          'left': (0, Tt, L, M), 'center': (L, Tt, M, M), 'right': (L + M, Tt, L, M),
          'bottomleft': (0, Tt + M, L, Bm), 'bottom': (L, Tt + M, M, Bm), 'bottomright': (L + M, Tt + M, L, Bm)}
b64 = {}
for n, (x, y, w, h) in pieces.items():
    out = f'{work}/dock-{n}.png'
    subprocess.run(['magick', f'{work}/dock-art.png', '-crop', f'{w*S}x{h*S}+{x*S}+{y*S}', '+repage', out], check=True)
    b64[n] = base64.b64encode(open(out, 'rb').read()).decode()

def dock(prefix, ox):
    p = prefix + '-' if prefix else ''
    return ''.join(f'<image id="{p}{n}" x="{ox + x + (4 if x >= L else 0) + (4 if x >= L + M else 0)}" '
                   f'y="{y + (4 if y >= Tt else 0) + (4 if y >= Tt + M else 0)}" width="{w}" height="{h}" '
                   f'preserveAspectRatio="none" xlink:href="data:image/png;base64,{b64[n]}"/>'
                   for n, (x, y, w, h) in pieces.items())

CLEAR = 'fill="#000000" fill-opacity="0"'
def clear_frame(prefix, b, ox, oy):
    p = prefix + '-'
    xs, ys = (ox, ox + b, ox + b + 40), (oy, oy + b, oy + b + 40)
    names = [['topleft', 'top', 'topright'], ['left', 'center', 'right'], ['bottomleft', 'bottom', 'bottomright']]
    sz = (b, 40, b)
    return ''.join(f'<rect id="{p}{names[j][i]}" x="{xs[i]}" y="{ys[j]}" width="{sz[i]}" height="{sz[j]}" {CLEAR}/>'
                   for j in range(3) for i in range(3))

svg = ('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="400" height="100" viewBox="0 0 400 100">'
       + dock('', 0) + dock('south', 120) + clear_frame('north', 3, 260, 0)
       + ''.join(f'<rect id="{p}hint-top-margin" x="{370 - 12 * i}" y="80" width="6" height="2" {CLEAR}/>' for i, p in enumerate(('', 'south-')))
       + f'<rect id="hint-stretch-borders" x="380" y="90" width="4" height="4" {CLEAR}/>'
       + f'<rect id="south-hint-stretch-borders" x="388" y="90" width="4" height="4" {CLEAR}/>' + '</svg>')
VARIANTS = [d for d in ('widgets', 'solid/widgets', 'translucent/widgets', 'opaque/widgets') if os.path.isdir(f'{T}/{d}')]
for d in VARIANTS:
    open(f'{T}/{d}/panel-background.svg', 'w').write(svg)

# ---- tasks.svg: no coloured cells; a soft plate for hover/focus and a short brass bar underneath
def task(prefix, ox, glow, bar):
    """transparent cell; optional light rising from the bottom (hover/focus) and a short bar under the icon"""
    p, bx, bt, bb = prefix + '-', 3, 8, 7
    xs, ys = (ox, ox + bx, ox + bx + 40), (0, bt, bt + 40)
    ws, hs = (bx, 40, bx), (bt, 40, bb)
    names = [['topleft', 'top', 'topright'], ['left', 'center', 'right'], ['bottomleft', 'bottom', 'bottomright']]
    o = ''
    for j in range(3):
        for i in range(3):
            n, box = names[j][i], f'x="{xs[i]}" y="{ys[j]}" width="{ws[i]}" height="{hs[j]}"'
            if n == 'center':     # the bar straddles the centre/bottom seam: upper half here ...
                o += f'<g id="{p}{n}"><rect {box} ' + (f'fill="url(#glow-{prefix})"' if glow else CLEAR) + '/>'
                o += f'<rect x="{xs[1]+13.5}" y="{ys[1]+40-0.84}" width="13" height="0.84" fill="{bar[0]}" fill-opacity="{bar[1]}"/></g>'
            elif n == 'bottom':   # ... lower half here
                o += f'<g id="{p}{n}"><rect {box} ' + (f'fill="{glow[0]}" fill-opacity="{glow[1]}"' if glow else CLEAR) + '/>'
                o += f'<rect x="{xs[1]+13.5}" y="{ys[2]}" width="13" height="1" fill="{bar[0]}" fill-opacity="{bar[1]}"/></g>'
            else:
                o += f'<rect id="{p}{n}" {box} {CLEAR}/>'
    o += f'<rect id="{p}hint-stretch-borders" x="{xs[1]}" y="60" width="3" height="3" {CLEAR}/>'
    return o
states = [('normal', None, ('#e2b04a', 0.95)), ('hover', ('#ffe9b0', 0.10), ('#f0c466', 1)),
          ('focus', ('#ffe9b0', 0.20), ('#ffd778', 1)), ('attention', ('#ff3a22', 0.45), ('#ff3a22', 1)),
          ('minimized', None, ('#9a8a66', 0.7))]
tsvg = '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="80" viewBox="0 0 400 80"><defs>'
tsvg += ''.join(f'<linearGradient id="glow-{n}" x1="0" y1="0" x2="0" y2="1"><stop offset="0.35" stop-color="{g[0]}" stop-opacity="0"/>'
                f'<stop offset="1" stop-color="{g[0]}" stop-opacity="{g[1]}"/></linearGradient>' for n, g, _ in states if g) + '</defs>'
tsvg += ''.join(task(n, i * 70, pl, br) for i, (n, pl, br) in enumerate(states)) + '</svg>'
for d in VARIANTS:
    open(f'{T}/{d}/tasks.svg', 'w').write(tsvg)
import xml.dom.minidom
xml.dom.minidom.parseString(svg); xml.dom.minidom.parseString(tsvg)
print('ok', len(svg), len(tsvg))
