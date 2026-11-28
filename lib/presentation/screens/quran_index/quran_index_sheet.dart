import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../../core/widgets/surah_name_text.dart';
import '../../controllers/riwaya_controller.dart';
import '../warsh/warsh_controller.dart';

class _IndexSurah {
  const _IndexSurah(this.number, this.ayahCount, this.page);
  final int number, ayahCount, page;
}

/// A place in the Mushaf: surah, ayah and page.
class _Spot {
  const _Spot(this.surah, this.ayah, this.page);
  final int surah, ayah, page;
}

class _IndexHizb {
  const _IndexHizb(this.number, this.juz, this.start, this.parts);
  final int number, juz;
  final _Spot start;

  /// Eighths (Warsh) or quarters (Hafs) after the start of the hizb.
  final List<_Spot> parts;
}

class _IndexData {
  const _IndexData(this.surahs, this.juz, this.hizbs, {required this.eighths});
  final List<_IndexSurah> surahs;
  final List<_Spot> juz;
  final List<_IndexHizb> hizbs;

  /// true: hizbs divided in eighths (Warsh), false: in quarters (Hafs).
  final bool eighths;
}

/// Surah / juz / hizb index (like the original Android app), for the given
/// riwaya. [onOpen] receives the 1-based Mushaf page to open.
class QuranIndexSheet extends StatelessWidget {
  const QuranIndexSheet({
    super.key,
    required this.riwaya,
    required this.onOpen,
  });

  final Riwaya riwaya;
  final ValueChanged<int> onOpen;

  static Future<void> show(Riwaya riwaya, ValueChanged<int> onOpen) =>
      Get.bottomSheet(
        QuranIndexSheet(riwaya: riwaya, onOpen: onOpen),
        isScrollControlled: true,
      );

  static Future<_IndexData>? _warshCache;

  static Future<_IndexData> _warsh() => _warshCache ??= () async {
    final quran = WarshController.instance.quran!;
    final surahs = [
      for (final s in quran.surahs)
        _IndexSurah(s.number, s.ayahCount, s.firstPage),
    ];
    final juz = <int, _Spot>{};
    for (final a in quran.ayahs) {
      juz.putIfAbsent(a.juz, () => _Spot(a.surah, a.ayah, a.page));
    }
    final raw =
        jsonDecode(await rootBundle.loadString('assets/warsh/hizb_warsh.json'))
            as List;
    _Spot spot(List p) => _Spot(p[0] as int, p[1] as int, p[2] as int);
    final hizbs = [
      for (final h in raw)
        _IndexHizb(
          h['hizb'] as int,
          h['juz'] as int,
          spot(h['start'] as List),
          [for (final e in h['eighths'] as List) spot(e as List)],
        ),
    ];
    return _IndexData(surahs, juz.values.toList(), hizbs, eighths: true);
  }();

  static _IndexData? _hafsCache;

  static _IndexData _hafs() => _hafsCache ??= () {
    final all = QuranLibrary.quranCtrl.surahs;
    final surahs = [
      for (final s in all)
        _IndexSurah(s.surahNumber, s.ayahs.length, s.ayahs.first.page),
    ];
    final juz = <int, _Spot>{};
    // In quran_library 4.x, `hizb` holds the hizb-quarter number (1..240).
    final quarters = <int, _Spot>{};
    for (final s in all) {
      for (final a in s.ayahs) {
        final spot = _Spot(s.surahNumber, a.ayahNumber, a.page);
        juz.putIfAbsent(a.juz, () => spot);
        final q = a.hizb ?? 0;
        if (q > 0) quarters.putIfAbsent(q, () => spot);
      }
    }
    final hizbs = <_IndexHizb>[];
    for (int h = 1; h <= 60; h++) {
      final start = quarters[(h - 1) * 4 + 1];
      if (start == null) continue;
      hizbs.add(
        _IndexHizb(h, (h + 1) ~/ 2, start, [
          for (int q = 2; q <= 4; q++)
            if (quarters[(h - 1) * 4 + q] != null) quarters[(h - 1) * 4 + q]!,
        ]),
      );
    }
    return _IndexData(surahs, juz.values.toList(), hizbs, eighths: false);
  }();

  Future<_IndexData> _data() async =>
      riwaya == Riwaya.warsh ? _warsh() : _hafs();

  void _open(int page) {
    Get.back();
    onOpen(page);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return DefaultTabController(
      length: 3,
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .88,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                TabBar(
                  labelColor: ink,
                  unselectedLabelColor: ink.withValues(alpha: .55),
                  indicatorColor: scheme.surface,
                  labelStyle: const TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: [
                    Tab(text: 'quran_sorah'.tr),
                    Tab(text: 'allJuz'.tr),
                    Tab(text: 'ahzab'.tr),
                  ],
                ),
                Expanded(
                  child: FutureBuilder<_IndexData>(
                    future: _data(),
                    builder: (_, snap) {
                      if (!snap.hasData) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: scheme.primary,
                          ),
                        );
                      }
                      final data = snap.data!;
                      return TabBarView(
                        children: [
                          _surahTab(data, ink, scheme),
                          _juzTab(data, ink, scheme),
                          _hizbTab(data, ink, scheme),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _number(int n, ColorScheme scheme, Color ink) => Container(
    width: 38,
    height: 38,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: scheme.surface.withValues(alpha: .18),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
    ),
    child: Text(
      '$n',
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: ink),
    ),
  );

  Widget _page(int page, Color ink) => Text(
    '$page',
    style: TextStyle(fontSize: 13, color: ink.withValues(alpha: .7)),
  );

  Widget _spotText(_Spot s, Color ink) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SurahNameText(number: s.surah, color: ink, height: 20),
      const SizedBox(width: 6),
      Text(
        '${'ayah'.tr} ${s.ayah}',
        style: TextStyle(
          fontFamily: 'kufi',
          fontSize: 12,
          color: ink.withValues(alpha: .75),
        ),
      ),
    ],
  );

  Widget _surahTab(_IndexData data, Color ink, ColorScheme scheme) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: data.surahs.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: scheme.surface.withValues(alpha: .25)),
      itemBuilder: (_, i) {
        final s = data.surahs[i];
        return ListTile(
          onTap: () => _open(s.page),
          leading: _number(s.number, scheme, ink),
          title: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SurahNameText(number: s.number, color: ink, height: 30),
          ),
          subtitle: Text(
            '${'aya_count'.tr}: ${s.ayahCount}',
            style: TextStyle(
              fontFamily: 'kufi',
              fontSize: 12,
              color: ink.withValues(alpha: .7),
            ),
          ),
          trailing: _page(s.page, ink),
        );
      },
    );
  }

  Widget _juzTab(_IndexData data, Color ink, ColorScheme scheme) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: data.juz.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: scheme.surface.withValues(alpha: .25)),
      itemBuilder: (_, i) {
        final j = data.juz[i];
        return ListTile(
          onTap: () => _open(j.page),
          leading: _number(i + 1, scheme, ink),
          title: Text(
            '${'juz'.tr} ${i + 1}',
            style: TextStyle(
              fontFamily: 'kufi',
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),
          subtitle: _spotText(j, ink),
          trailing: _page(j.page, ink),
        );
      },
    );
  }

  Widget _hizbTab(_IndexData data, Color ink, ColorScheme scheme) {
    final fractions = data.eighths
        ? const ['⅛', '¼', '⅜', '½', '⅝', '¾', '⅞']
        : const ['¼', '½', '¾'];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: data.hizbs.length,
      itemBuilder: (context, i) {
        final h = data.hizbs[i];
        return Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            iconColor: ink,
            collapsedIconColor: ink.withValues(alpha: .6),
            tilePadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: GestureDetector(
              onTap: () => _open(h.start.page),
              child: _number(h.number, scheme, ink),
            ),
            title: GestureDetector(
              onTap: () => _open(h.start.page),
              child: Text(
                '${'hizb'.tr} ${h.number}',
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
            ),
            subtitle: GestureDetector(
              onTap: () => _open(h.start.page),
              child: Row(
                children: [
                  Flexible(child: _spotText(h.start, ink)),
                  const SizedBox(width: 8),
                  Text(
                    '· ${'juz'.tr} ${h.juz} · ${'page'.tr} ${h.start.page}',
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 11,
                      color: ink.withValues(alpha: .6),
                    ),
                  ),
                ],
              ),
            ),
            children: [
              for (int p = 0; p < h.parts.length; p++)
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 56,
                    end: 16,
                  ),
                  onTap: () => _open(h.parts[p].page),
                  leading: Text(
                    p < fractions.length ? fractions[p] : '',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: scheme.primary,
                    ),
                  ),
                  title: _spotText(h.parts[p], ink),
                  trailing: _page(h.parts[p].page, ink),
                ),
            ],
          ),
        );
      },
    );
  }
}
