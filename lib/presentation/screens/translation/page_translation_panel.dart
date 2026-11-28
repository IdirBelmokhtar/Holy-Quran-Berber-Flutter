import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../../core/widgets/book_spread.dart';
import '../../../core/widgets/kabyle_translation_images.dart';
import '../../../core/widgets/surah_name_text.dart';
import '../../../core/widgets/translator_credit.dart';
import '../../controllers/riwaya_controller.dart';
import '../main_shell/main_shell.dart';
import '../quran_page/quran.dart';
import '../warsh/warsh_controller.dart';

class _PanelVerse {
  const _PanelVerse(this.surah, this.ayah, this.text);
  final int surah, ayah;
  final String text;
}

/// Side panel for wide screens (iPad, desktop web): the Kabyle translation
/// of the verses on the page currently open in the reader.
class PageTranslationPanel extends StatelessWidget {
  const PageTranslationPanel({super.key});

  List<_PanelVerse> _versesOn(Riwaya riwaya, int page) {
    if (riwaya == Riwaya.warsh) {
      final quran = WarshController.instance.quran;
      if (quran == null) return const [];
      return [
        for (final a in quran.pages[page - 1])
          _PanelVerse(a.surah, a.ayah, a.text),
      ];
    }
    final verses = <_PanelVerse>[];
    for (final s in QuranLibrary.quranCtrl.surahs) {
      for (final a in s.ayahs) {
        if (a.page == page)
          verses.add(_PanelVerse(s.surahNumber, a.ayahNumber, a.text));
      }
    }
    return verses;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return Material(
      color: Color.alphaBlend(
        scheme.surface.withValues(alpha: .08),
        scheme.primaryContainer,
      ),
      child: SafeArea(
        left: false,
        right: false,
        child: Obx(() {
          final riwaya = RiwayaController.instance.current.value;
          final page = riwaya == Riwaya.warsh
              ? WarshController.instance.currentPage.value
              : QuranController.instance.state.currentPageNumber.value;
          // Re-read when the Warsh data finishes loading.
          WarshController.instance.ready.value;
          // Two facing pages: the verses of both.
          final first = BookSpread.active.value
              ? BookSpread.firstPageOf(BookSpread.spreadOf(page))
              : page.clamp(1, 604);
          final last = BookSpread.active.value
              ? (first + 1).clamp(1, 604)
              : first;
          final verses = [
            for (int p = first; p <= last; p++) ..._versesOn(riwaya, p),
          ];
          final background = Color.alphaBlend(
            scheme.surface.withValues(alpha: .08),
            scheme.primaryContainer,
          );
          return FutureBuilder<Map<String, int>>(
            future: KabyleImageIndex.of(riwaya),
            builder: (_, snap) {
              final parts = snap.data ?? const {};
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Row(
                    children: [
                      Icon(Icons.translate_rounded, color: ink),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'kabyleTranslation'.tr,
                          style: TextStyle(
                            fontFamily: 'kufi',
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: ink,
                          ),
                        ),
                      ),
                      Text(
                        first == last
                            ? '${'page'.tr} $first'
                            : '${'page'.tr} $first–$last',
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 12,
                          color: ink.withValues(alpha: .7),
                        ),
                      ),
                      IconButton(
                        tooltip: 'hideTranslation'.tr,
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            MainShellController.instance.toggleTranslationPanel,
                        icon: Icon(Icons.close_rounded, color: ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const TranslatorCredit(),
                  const SizedBox(height: 8),
                  for (final v in verses) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
                      child: Row(
                        children: [
                          SurahNameText(
                            number: v.surah,
                            color: ink,
                            height: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${'ayah'.tr} ${v.ayah}',
                            style: TextStyle(
                              fontFamily: 'kufi',
                              fontSize: 12,
                              color: ink.withValues(alpha: .7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if ((parts['${v.surah}:${v.ayah}'] ?? 0) > 0)
                      KabyleTranslationImages(
                        riwaya: riwaya,
                        surah: v.surah,
                        ayah: v.ayah,
                        parts: parts['${v.surah}:${v.ayah}']!,
                        height: 28,
                        background: background,
                      ),
                    Divider(color: scheme.surface.withValues(alpha: .3)),
                  ],
                ],
              );
            },
          );
        }),
      ),
    );
  }
}
