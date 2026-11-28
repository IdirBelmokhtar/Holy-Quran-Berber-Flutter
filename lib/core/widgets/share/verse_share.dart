import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../../presentation/controllers/riwaya_controller.dart';
import '../../../presentation/controllers/theme_controller.dart';
import '../app_logo.dart';
import '../kabyle_translation_images.dart';
import '../surah_name_text.dart';

/// A verse to share (riwaya-independent).
class SharedVerse {
  const SharedVerse({
    required this.riwaya,
    required this.surah,
    required this.ayah,
    required this.text,
    required this.font,
  });

  final Riwaya riwaya;
  final int surah;
  final int ayah;
  final String text;

  /// Mushaf font of the riwaya.
  final String font;
}

/// Share a verse as text, as an image, or as an image with its Kabyle
/// translation (the app's own card design).
class VerseShare {
  static Future<void> showOptions(SharedVerse verse) {
    return Get.bottomSheet(
      _ShareOptionsSheet(verse: verse),
      isScrollControlled: true,
    );
  }

  static String _caption(SharedVerse v) =>
      '﴿${v.text.trim()}﴾\n[${v.surah}:${v.ayah} · ${v.riwaya.nameKey.tr}]\n\n${'appName'.tr}';

  static Future<void> shareText(SharedVerse v) =>
      SharePlus.instance.share(ShareParams(text: _caption(v)));

  static Future<void> shareImage(
    SharedVerse v, {
    required bool withKabyle,
  }) async {
    int parts = 0;
    if (withKabyle) {
      final index = await KabyleImageIndex.of(v.riwaya);
      parts = index['${v.surah}:${v.ayah}'] ?? 0;
      // The images are streamed: have them downloaded before the capture.
      final context = Get.context;
      if (context != null) {
        try {
          await Future.wait([
            for (int i = 0; i < parts; i++)
              precacheImage(
                CachedNetworkImageProvider(
                  KabyleTranslationImages.urlOf(v.riwaya, v.surah, v.ayah, i),
                ),
                context,
              ),
          ]).timeout(const Duration(seconds: 15));
        } catch (_) {
          // Offline or slow: share what is available.
        }
      }
    }
    final theme = ThemeController.themeDataOf(
      ThemeController.instance.selectedTheme == AppTheme.dark
          ? AppTheme.blue
          : ThemeController.instance.selectedTheme,
    );
    final bytes = await ScreenshotController().captureFromWidget(
      Theme(
        data: theme,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: VerseShareCard(verse: v, kabyleParts: parts),
        ),
      ),
      context: Get.context,
      pixelRatio: 3,
      // Let the bundled images (banner, Kabyle translation) load.
      delay: const Duration(milliseconds: 700),
    );
    final dir = await getTemporaryDirectory();
    final file = await File(
      '${dir.path}/verse_${v.surah}_${v.ayah}.png',
    ).writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: _caption(v)),
    );
  }
}

/// The shared image: logo header, surah banner, verse, optional Kabyle
/// translation and a footer.
class VerseShareCard extends StatelessWidget {
  const VerseShareCard({super.key, required this.verse, this.kabyleParts = 0});

  final SharedVerse verse;
  final int kabyleParts;

  static const _bannerByTheme = {
    AppTheme.blue: 'assets/svg/surah_banner1.svg',
    AppTheme.brown: 'assets/svg/surah_banner2.svg',
    AppTheme.old: 'assets/svg/surah_banner4.svg',
    AppTheme.dark: 'assets/svg/surah_banner1.svg',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final paper = scheme.primaryContainer;
    final ink = scheme.inversePrimary;
    return Container(
      width: 400,
      color: paper,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            color: scheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                const AppLogo(size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'appName'.tr,
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: scheme.secondary,
                    ),
                  ),
                ),
                Text(
                  verse.riwaya.nameKey.tr,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 11,
                    color: scheme.secondary.withValues(alpha: .85),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset(
                    _bannerByTheme[ThemeController.instance.selectedTheme] ??
                        'assets/svg/surah_banner1.svg',
                    height: 44,
                    width: double.infinity,
                    fit: BoxFit.fill,
                  ),
                  SurahNameText(number: verse.surah, color: ink, height: 30),
                ],
              ),
            ),
          ),
          // Verse
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            child: Text(
              verse.text.trim(),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: verse.font,
                fontSize: 26,
                height: 2.0,
                color: ink,
              ),
            ),
          ),
          if (kabyleParts > 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Divider(color: scheme.surface, thickness: 1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 4, 30, 12),
              child: Column(
                children: [
                  Text(
                    'ⵣ ${'kabyleTranslation'.tr}',
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 11,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  KabyleTranslationImages(
                    riwaya: verse.riwaya,
                    surah: verse.surah,
                    ayah: verse.ayah,
                    parts: kabyleParts,
                    height: 30,
                    background: paper,
                    dark: false,
                  ),
                ],
              ),
            ),
          ],
          // Footer
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: scheme.surface.withValues(alpha: .6)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SurahNameText(number: verse.surah, color: ink, height: 18),
                const SizedBox(width: 8),
                Text(
                  '${'ayah'.tr} ${verse.ayah}',
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 12,
                    color: ink.withValues(alpha: .75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareOptionsSheet extends StatefulWidget {
  const _ShareOptionsSheet({required this.verse});

  final SharedVerse verse;

  @override
  State<_ShareOptionsSheet> createState() => _ShareOptionsSheetState();
}

class _ShareOptionsSheetState extends State<_ShareOptionsSheet> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;

    Widget option(IconData icon, String label, VoidCallback onTap) => ListTile(
      enabled: !_busy,
      leading: Icon(icon, color: ink),
      title: Text(
        label,
        style: TextStyle(fontFamily: 'kufi', color: ink),
      ),
      onTap: onTap,
    );

    return Material(
      color: scheme.primaryContainer,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              option(
                Icons.short_text_rounded,
                'shareText'.tr,
                () => _run(() => VerseShare.shareText(widget.verse)),
              ),
              option(
                Icons.image_outlined,
                'shareImage'.tr,
                () => _run(
                  () => VerseShare.shareImage(widget.verse, withKabyle: false),
                ),
              ),
              option(
                Icons.translate_rounded,
                'shareImageKabyle'.tr,
                () => _run(
                  () => VerseShare.shareImage(widget.verse, withKabyle: true),
                ),
              ),
              if (_busy)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircularProgressIndicator(color: scheme.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
