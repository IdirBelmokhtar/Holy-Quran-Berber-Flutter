"""Build the app's own decorative SVGs (number frame, surah banners,
bookmark ribbons, slider thumb, corner decorations).

Usage: python3 tool/build_ornaments.py

Each file keeps the name and viewBox of the asset it replaces so call sites
keep working. The motif is the 8-pointed star (two overlapping squares).
"""
import math
import os

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'svg')
GREEN = '#254D32'
GOLD = '#CDAD80'


def star(cx, cy, r, rot=0.0):
    """8-pointed star outline (union of two squares) as a path."""
    inner = r * math.cos(math.radians(45)) / math.cos(math.radians(22.5))
    pts = []
    for k in range(16):
        ang = math.radians(rot - 90 + k * 22.5)
        rad = r if k % 2 == 0 else inner
        pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
    return 'M' + ' L'.join(f'{x:.2f},{y:.2f}' for x, y in pts) + ' Z'


def svg(w, h, body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">{body}</svg>\n'


def write(name, content):
    with open(os.path.join(OUT, name), 'w') as f:
        f.write(content)


def number_frame():
    cx, cy, r = 26, 26.5, 24
    write('sora_num.svg', svg(52, 53,
        f'<path d="{star(cx, cy, r, 22.5)}" fill="none" stroke="{GREEN}" stroke-width="2.2" stroke-linejoin="round"/>'
        f'<path d="{star(cx, cy, r * 0.8, 22.5)}" fill="none" stroke="{GREEN}" stroke-width="0.8" stroke-linejoin="round"/>'))


def banner(name, main, accent, inside):
    w, h = 373, 39
    body = (
        f'<rect x="1.5" y="1.5" width="{w - 3}" height="{h - 3}" rx="18" fill="{inside}" stroke="{main}" stroke-width="3"/>'
        f'<rect x="6" y="6" width="{w - 12}" height="{h - 12}" rx="13.5" fill="none" stroke="{accent}" stroke-width="1"/>'
    )
    for cx in (22, w - 22):
        body += f'<path d="{star(cx, h / 2, 10)}" fill="{accent}" stroke="{main}" stroke-width="1"/>'
        body += f'<circle cx="{cx}" cy="{h / 2}" r="2.6" fill="{main}"/>'
    for cx in (44, w - 44):
        body += f'<circle cx="{cx}" cy="{h / 2}" r="2" fill="{accent}"/>'
    write(name, svg(w, h, body))


def ribbon(name, main, accent):
    w, h = 120, 237
    body = (
        f'<path d="M8,0 H112 V226 L60,196 L8,226 Z" fill="{main}"/>'
        f'<path d="M16,0 V207 L60,182 L104,207 V0" fill="none" stroke="{accent}" stroke-width="2.5"/>'
        f'<path d="{star(60, 140, 20)}" fill="{accent}"/>'
        f'<circle cx="60" cy="140" r="6" fill="{main}"/>'
    )
    write(name, svg(w, h, body))


def ayah_marker():
    w, h = 214, 265
    body = (
        f'<path d="M32,8 H182 V252 L107,202 L32,252 Z" fill="{GOLD}" stroke="{GREEN}" stroke-width="8" stroke-linejoin="round"/>'
        f'<path d="{star(107, 100, 42)}" fill="#FFFFFF" stroke="{GREEN}" stroke-width="4"/>'
    )
    write('ayah_bookmarked.svg', svg(w, h, body))


def slider_thumb():
    body = (
        f'<path d="{star(57, 57, 52)}" fill="{GOLD}" stroke="{GREEN}" stroke-width="5" stroke-linejoin="round"/>'
        f'<circle cx="57" cy="57" r="16" fill="{GREEN}"/>'
    )
    write('slider_ic.svg', svg(114, 114, body))


def corner_decoration():
    body = ''
    for cx, cy, r in [(610, 600, 95), (420, 640, 38), (640, 410, 38), (290, 670, 20), (670, 280, 20)]:
        body += f'<path d="{star(cx, cy, r)}" fill="{GOLD}" stroke="#39412A" stroke-width="{max(3, r / 12):.1f}"/>'
        body += f'<circle cx="{cx}" cy="{cy}" r="{r * 0.28:.1f}" fill="#39412A"/>'
    write('decorations.svg', svg(719, 709, body))


def button_curve():
    write('button_curve.svg', svg(75, 49,
        f'<path d="M0,0 H75 C58,0 58,47 37.5,47 C17,47 17,0 0,0 Z" fill="{GREEN}"/>'))


if __name__ == '__main__':
    number_frame()
    banner('surah_banner1.svg', GREEN, GOLD, '#FFFFFF')
    banner('surah_banner2.svg', '#77554B', '#CD9974', '#FFFFFF')
    banner('surah_banner3.svg', GREEN, GOLD, '#1E1E1E')
    banner('surah_banner4.svg', '#232C13', '#CD9974', '#FFFFFF')
    ribbon('bookmark.svg', GREEN, GOLD)
    ribbon('bookmark2.svg', '#77554B', GOLD)
    ribbon('bookmark3.svg', '#232C13', GOLD)
    ribbon('bookmarked.svg', '#CD9974', '#FFFFFF')
    ayah_marker()
    slider_thumb()
    corner_decoration()
    button_curve()
    print('ornaments written')
