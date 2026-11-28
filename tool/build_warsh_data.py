"""Build the Warsh assets used by the app (no data is modified).

Usage:
  python3 tool/build_warsh_data.py <warshData_v3.db>

Writes:
  assets/warsh/quran_warsh.json        ayahs of the Warsh Mushaf (604 pages)
  assets/warsh/tafsir_muyassar.json    Tafsir al-Muyassar in Warsh numbering
                                       (from the Android app, 2nd argument)

  assets/warsh/hizb_warsh.json         60 hizbs, each with its 7 eighths (thumun)
                                       (from the Android juz.json, 3rd argument)

Usage: python3 tool/build_warsh_data.py <warshData_v3.db> <"Tafsir al-Muyassar" folder> <juz.json>
"""
import json
import os
import re
import sqlite3
import sys

ROOT = os.path.join(os.path.dirname(__file__), '..')
OUT = os.path.join(ROOT, 'assets', 'warsh')


def build_quran(db_path):
    con = sqlite3.connect(db_path)
    rows = con.execute(
        'SELECT id, CAST(page AS INTEGER), sura_no, aya_no, jozz, '
        'line_start, line_end, aya_text, aya_text_search, sura_name_ar, sura_name_en '
        'FROM holy_quran ORDER BY id').fetchall()
    surahs = {}
    ayahs = []
    for (id_, page, sura, aya, juz, ls, le, text, search, name_ar, name_en) in rows:
        ayahs.append([id_, page, sura, aya, juz, ls, le, text, search])
        surahs.setdefault(sura, [sura, name_ar, name_en, 0])
        surahs[sura][3] += 1
    data = {
        'riwaya': 'warsh',
        'fields': ['id', 'page', 'surah', 'ayah', 'juz', 'lineStart', 'lineEnd', 'text', 'search'],
        'surahFields': ['number', 'nameAr', 'nameEn', 'ayahCount'],
        'surahs': [surahs[k] for k in sorted(surahs)],
        'ayahs': ayahs,
    }
    with open(os.path.join(OUT, 'quran_warsh.json'), 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    print(f'{len(ayahs)} ayahs, {len(surahs)} surahs, {max(r[1] for r in rows)} pages')



def build_tafsir(folder):
    out = {}
    for name in sorted(os.listdir(folder)):
        if not name.endswith('.json') or name.startswith('._'):
            continue
        with open(os.path.join(folder, name), encoding='utf-8') as f:
            # The source files contain raw line breaks inside strings.
            data = json.loads(f.read(), strict=False)
        surah = int(data['index'])
        for key, text in data['verse'].items():
            ayah = int(key.split('_')[1])
            out[f'{surah}:{ayah}'] = ' '.join(text.split())
    with open(os.path.join(OUT, 'tafsir_muyassar.json'), 'w', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, separators=(',', ':'))
    print(f'{len(out)} tafsir entries')


def build_hizbs(db_path, juz_json):
    con = sqlite3.connect(db_path)
    page_of = {
        (s, a): p for s, a, p in con.execute(
            'SELECT sura_no, aya_no, CAST(page AS INTEGER) FROM holy_quran')
    }
    with open(juz_json, encoding='utf-8') as f:
        juz_list = json.load(f)
    hizbs = []
    for j, juz in enumerate(juz_list, start=1):
        for start in juz['list']:
            # The Android file is 0-based (surah and ayah).
            s, a = start['surah'] + 1, start['ayah'] + 1
            eighths = []
            for t in start['thoemoens']:
                ts, ta = t['surah'] + 1, t['ayah'] + 1
                eighths.append([ts, ta, page_of[(ts, ta)]])
            hizbs.append({
                'hizb': len(hizbs) + 1,
                'juz': j,
                'start': [s, a, page_of[(s, a)]],
                'eighths': eighths,
            })
    with open(os.path.join(OUT, 'hizb_warsh.json'), 'w', encoding='utf-8') as f:
        json.dump(hizbs, f, separators=(',', ':'))
    print(f'{len(hizbs)} hizbs')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    build_quran(sys.argv[1])
    if len(sys.argv) > 2:
        build_tafsir(sys.argv[2])
    if len(sys.argv) > 3:
        build_hizbs(sys.argv[1], sys.argv[3])
