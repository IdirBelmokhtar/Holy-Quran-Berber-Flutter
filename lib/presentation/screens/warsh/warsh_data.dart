import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One ayah of the Warsh Mushaf (from assets/warsh/quran_warsh.json).
class WarshAyah {
  const WarshAyah({
    required this.id,
    required this.page,
    required this.surah,
    required this.ayah,
    required this.juz,
    required this.text,
    required this.search,
  });

  final int id;

  /// 1-based Mushaf page (1..604).
  final int page;
  final int surah;

  /// Ayah number in Warsh numbering.
  final int ayah;
  final int juz;

  /// Text ending with the ayah-number glyph of the Warsh fonts.
  final String text;

  /// Text without diacritics, for searching.
  final String search;
}

class WarshSurah {
  WarshSurah({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.ayahCount,
  });

  final int number;
  final String nameAr;
  final String nameEn;
  final int ayahCount;
  int firstPage = 1;
}

/// The whole Warsh Mushaf, loaded once and kept in memory (~6k ayahs).
class WarshQuran {
  WarshQuran._(this.ayahs, this.surahs, this._imageParts) {
    pages = List.generate(604, (_) => <WarshAyah>[]);
    for (final a in ayahs) {
      pages[a.page - 1].add(a);
    }
    for (final s in surahs) {
      s.firstPage = ayahs.firstWhere((a) => a.surah == s.number).page;
    }
  }

  static const int pageCount = 604;
  static Future<WarshQuran>? _loading;

  final List<WarshAyah> ayahs;
  final List<WarshSurah> surahs;
  late final List<List<WarshAyah>> pages;
  final Map<String, int> _imageParts;

  static Future<WarshQuran> load() => _loading ??= _load();

  static Future<WarshQuran> _load() async {
    final quranJson = await rootBundle.loadString(
      'assets/warsh/quran_warsh.json',
    );
    final partsJson = await rootBundle.loadString(
      'assets/kabyle/warsh_image_parts.json',
    );
    return compute(_parse, [quranJson, partsJson]);
  }

  static WarshQuran _parse(List<String> sources) {
    final data = jsonDecode(sources[0]) as Map<String, dynamic>;
    final ayahs = [
      for (final r in data['ayahs'] as List)
        WarshAyah(
          id: r[0] as int,
          page: r[1] as int,
          surah: r[2] as int,
          ayah: r[3] as int,
          juz: r[4] as int,
          text: r[7] as String,
          search: r[8] as String,
        ),
    ];
    final surahs = [
      for (final s in data['surahs'] as List)
        WarshSurah(
          number: s[0] as int,
          nameAr: s[1] as String,
          nameEn: s[2] as String,
          ayahCount: s[3] as int,
        ),
    ];
    final parts = (jsonDecode(sources[1]) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as int),
    );
    return WarshQuran._(ayahs, surahs, parts);
  }

  WarshSurah surah(int number) => surahs[number - 1];

  WarshAyah? ayahOf(int surah, int ayah) {
    for (final a in ayahs) {
      if (a.surah == surah && a.ayah == ayah) return a;
    }
    return null;
  }

  /// Number of Kabyle translation image parts for an ayah (0 = Basmala).
  int kabyleImageParts(int surah, int ayah) => _imageParts['$surah:$ayah'] ?? 0;

  /// Simple search ignoring diacritics; returns at most [limit] ayahs.
  List<WarshAyah> search(String query, {int limit = 200}) {
    final q = normalize(query);
    if (q.length < 2) return const [];
    final out = <WarshAyah>[];
    for (final a in ayahs) {
      if (normalize(a.search).contains(q)) {
        out.add(a);
        if (out.length >= limit) break;
      }
    }
    return out;
  }

  /// Removes Arabic diacritics and unifies alef/yaa/taa-marbuta forms.
  static String normalize(String s) {
    return s
        .replaceAll(
          RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]'),
          '',
        )
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }
}

/// Tafsir al-Muyassar in Warsh numbering (from the original Android app).
class WarshTafsir {
  static Future<Map<String, String>>? _loading;

  static Future<Map<String, String>> load() => _loading ??= _load();

  static Future<Map<String, String>> _load() async {
    final json = await rootBundle.loadString(
      'assets/warsh/tafsir_muyassar.json',
    );
    return compute(_parse, json);
  }

  static Map<String, String> _parse(String json) =>
      (jsonDecode(json) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v as String),
      );
}
