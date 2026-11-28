import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Sources of the texts used in the app (translation, tafsir, Mushaf).
class SourcesCard extends StatelessWidget {
  const SourcesCard({super.key});

  static const translationArchiveUrl =
      'https://archive.org/details/quran-tamazight/';
  static const quranComplexUrl =
      'https://qurancomplex.gov.sa/isdarat-translations/';

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // No browser available: nothing to do.
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;

    Widget entry(String titleKey, String bodyKey, {List<Widget>? links}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titleKey.tr,
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bodyKey.tr,
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 14,
                height: 1.6,
                color: ink.withValues(alpha: .85),
              ),
            ),
            if (links != null) Wrap(spacing: 8, children: links),
          ],
        ),
      );
    }

    Widget link(String labelKey, String url) => TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        padding: EdgeInsets.zero,
      ),
      onPressed: () => _open(url),
      icon: const Icon(Icons.open_in_new_rounded, size: 16),
      label: Text(labelKey.tr, style: const TextStyle(fontFamily: 'kufi')),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: .08),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: scheme.surface.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: ink),
              const SizedBox(width: 8),
              Text(
                'sourcesTitle'.tr,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          entry(
            'kabyleTranslation',
            'sourceKabyleTranslation',
            links: [
              link('sourceLinkArchive', translationArchiveUrl),
              link('sourceLinkQuranComplex', quranComplexUrl),
            ],
          ),
          entry('tafsirMuyassar', 'sourceTafsirMuyassar'),
          entry('sourceMushafTitle', 'sourceMushaf'),
        ],
      ),
    );
  }
}
