"""Count the Kabyle translation image parts of each ayah (data not modified).

Usage: python3 tool/build_kabyle_manifest.py

Reads  assets/data/translate_kabyle_image_<riwaya>/translate_SSS/AAA_P.jpg
Writes assets/kabyle/<riwaya>_image_parts.json  {"surah:ayah": parts}
so the app loads exactly the existing images (ayah 0 = Basmala).
"""
import json
import os
import re

ROOT = os.path.join(os.path.dirname(__file__), '..')
OUT = os.path.join(ROOT, 'assets', 'kabyle')
PART = re.compile(r'^(\d+)_(\d+)\.jpg$')


def build(riwaya):
    base = os.path.join(ROOT, 'assets', 'data', f'translate_kabyle_image_{riwaya}')
    parts = {}
    for folder in sorted(os.listdir(base)):
        m = re.match(r'translate_(\d+)$', folder)
        if not m:
            continue
        surah = int(m.group(1))
        for name in os.listdir(os.path.join(base, folder)):
            pm = PART.match(name)
            if pm:
                key = f'{surah}:{int(pm.group(1))}'
                parts[key] = max(parts.get(key, 0), int(pm.group(2)) + 1)
    with open(os.path.join(OUT, f'{riwaya}_image_parts.json'), 'w') as f:
        json.dump(parts, f, separators=(',', ':'), sort_keys=True)
    print(f'{riwaya}: {len(parts)} ayahs')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for r in ('hafs', 'warsh'):
        build(r)
