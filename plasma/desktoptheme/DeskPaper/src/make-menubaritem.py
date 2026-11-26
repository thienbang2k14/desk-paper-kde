#!/usr/bin/env python3
"""Builds widgets/menubaritem.svg: the hover / pressed pill behind the global-menu titles
(File, Edit, ...). The pill is rendered with rsvg-convert and embedded as 9 PNG slices so it
stays a rounded pill at any size. Usage: make-menubaritem.py <workdir>"""
import os, sys, subprocess, base64, xml.dom.minidom
T = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
work = sys.argv[1]
CL = 'fill="#000" fill-opacity="0"'
bx, bt, M, S = 7, 19, 40, 4            # side border, top/bottom border, stretch part, px per unit
W, H = bx * 2 + M, bt * 2 + M
xs, ys, ws, hs = (0, bx, bx + M), (0, bt, bt + M), (bx, M, bx), (bt, M, bt)
names = [['topleft', 'top', 'topright'], ['left', 'center', 'right'], ['bottomleft', 'bottom', 'bottomright']]

def state(pre, ox, fill, fo, so):
    p, o = pre + '-', ''
    if fill:
        art = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}"><rect x="1.5" y="13.5" width="{W-3}" '
               f'height="{H-27}" rx="6" fill="{fill}" fill-opacity="{fo}" stroke="{fill}" stroke-opacity="{so}" stroke-width="1"/></svg>')
        open(f'{work}/{pre}.svg', 'w').write(art)
        subprocess.run(['rsvg-convert', '-z', str(S), '-o', f'{work}/{pre}.png', f'{work}/{pre}.svg'], check=True)
    for j in range(3):
        for i in range(3):
            n, x, y = names[j][i], ox + xs[i] + 4 * i, ys[j] + 4 * j
            if fill:
                out = f'{work}/{pre}-{n}.png'
                subprocess.run(['magick', f'{work}/{pre}.png', '-crop', f'{ws[i]*S}x{hs[j]*S}+{xs[i]*S}+{ys[j]*S}', '+repage', out], check=True)
                b = base64.b64encode(open(out, 'rb').read()).decode()
                o += (f'<image id="{p}{n}" x="{x}" y="{y}" width="{ws[i]}" height="{hs[j]}" preserveAspectRatio="none" '
                      f'xlink:href="data:image/png;base64,{b}"/>')
            else:
                o += f'<rect id="{p}{n}" x="{x}" y="{y}" width="{ws[i]}" height="{hs[j]}" {CL}/>'
    for k, (n, w, h) in enumerate((('top', 4, 3), ('bottom', 4, 3), ('left', 10, 4), ('right', 10, 4))):
        o += f'<rect id="{p}hint-{n}-margin" x="{ox+k*12}" y="100" width="{w}" height="{h}" {CL}/>'
    return o + f'<rect id="{p}hint-stretch-borders" x="{ox+52}" y="100" width="3" height="3" {CL}/>'

svg = ('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="260" height="110" viewBox="0 0 260 110">'
       + state('normal', 0, None, 0, 0) + state('hover', 85, '#ff5a36', 0.16, 0.45) + state('pressed', 170, '#ff5a36', 0.34, 0.8) + '</svg>')
xml.dom.minidom.parseString(svg)
for d in ('widgets', 'solid/widgets', 'translucent/widgets', 'opaque/widgets'):
    if os.path.isdir(f'{T}/{d}'):
        open(f'{T}/{d}/menubaritem.svg', 'w').write(svg)
print('ok', len(svg))
