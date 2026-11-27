"""Build the app's UI icon SVGs from Lucide (ISC license, https://lucide.dev).

Usage: python3 tool/build_icons.py <path-to-lucide-static/icons>

Each icon keeps the file name and viewBox of the asset it replaces, so call
sites keep working unchanged. Colors are written explicitly (no
currentColor) so the icons look right whether they are drawn as-is, tinted
(srcIn) or modulated by the app.
"""
import os
import re
import sys

GREEN = '#254D32'
GOLD = '#CDAD80'
WHITE = '#FFFFFF'

# file name: (lucide icon, viewBox w, viewBox h, stroke, fill, scale)
ICONS = {
    'alert.svg': ('triangle-alert', 512, 461, '#B7791F', 'none', 0.9),
    'arrow_down.svg': ('chevron-down', 417, 307, GREEN, 'none', 1.0),
    'backward.svg': ('rotate-ccw', 355, 355, GREEN, 'none', 0.9),
    'rewind.svg': ('rotate-cw', 355, 355, GREEN, 'none', 0.9),
    'bookmark_icon.svg': ('bookmark', 18, 27, GREEN, 'none', 1.0),
    'bookmark_icon2.svg': ('bookmark', 18, 26, GREEN, GOLD, 1.0),
    'bookmark_list.svg': ('bookmark-check', 28, 29, GREEN, 'none', 0.95),
    'check_mark.svg': ('circle-check', 512, 512, '#2E7D32', 'none', 0.9),
    'close.svg': ('circle-x', 32, 32, GREEN, 'none', 0.95),
    'copy_icon.svg': ('copy', 25, 25, GREEN, 'none', 0.9),
    'font_size.svg': ('a-large-small', 32, 27, GREEN, 'none', 1.0),
    'home.svg': ('house', 35, 35, WHITE, 'none', 0.9),
    'list_icon.svg': ('list', 29, 29, GREEN, 'none', 0.95),
    'notifications.svg': ('bell', 512, 512, WHITE, 'none', 0.9),
    'options.svg': ('settings', 512, 512, WHITE, 'none', 0.9),
    'pause_arrow.svg': ('pause', 21, 24, GREEN, 'none', 1.0),
    'play-arrow.svg': ('play', 27, 27, GREEN, 'none', 0.9),
    'play_all.svg': ('circle-play', 124, 124, GREEN, 'none', 0.9),
    'playlist.svg': ('list-music', 22, 22, GREEN, 'none', 0.95),
    'search_icon.svg': ('search', 33, 33, GREEN, 'none', 0.9),
    'share_icon.svg': ('share-2', 25, 25, GREEN, 'none', 0.9),
    'tafseer_white.svg': ('book-open-text', 1280, 520, WHITE, 'none', 0.9),
    'tafsir_icon.svg': ('book-open-text', 25, 25, GREEN, 'none', 0.9),
}


def inner(svg_text):
    body = svg_text[svg_text.index('>', svg_text.index('<svg')) + 1:svg_text.rindex('</svg>')]
    return re.sub(r'\s+', ' ', body).strip()


def build(src_dir, out_dir):
    for out_name, (icon, w, h, stroke, fill, scale) in ICONS.items():
        with open(os.path.join(src_dir, icon + '.svg')) as f:
            body = inner(f.read())
        s = min(w, h) / 24.0 * scale
        tx = (w - 24 * s) / 2
        ty = (h - 24 * s) / 2
        svg = (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">'
            f'<!-- Lucide "{icon}" (ISC) -->'
            f'<g transform="translate({tx:.3f} {ty:.3f}) scale({s:.4f})" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
            f'{body}</g></svg>\n'
        )
        with open(os.path.join(out_dir, out_name), 'w') as f:
            f.write(svg)
    print(f'{len(ICONS)} icons written to {out_dir}')


if __name__ == '__main__':
    build(sys.argv[1], os.path.join(os.path.dirname(__file__), '..', 'assets', 'svg'))
