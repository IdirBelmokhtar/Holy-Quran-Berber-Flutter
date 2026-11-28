import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../presentation/controllers/riwaya_controller.dart';
import '../../presentation/controllers/theme_controller.dart';
import '../utils/constants/api_constants.dart';

/// Number of Kabyle translation image parts per ayah, for each riwaya
/// (assets/kabyle/<riwaya>_image_parts.json, built by
/// tool/build_kabyle_manifest.py). Ayah 0 is the Basmala.
class KabyleImageIndex {
  static final Map<Riwaya, Future<Map<String, int>>> _cache = {};

  static Future<Map<String, int>> of(Riwaya riwaya) =>
      _cache[riwaya] ??= rootBundle
          .loadString('assets/kabyle/${riwaya.name}_image_parts.json')
          .then(
            (s) => (jsonDecode(s) as Map<String, dynamic>).map(
              (k, v) => MapEntry(k, v as int),
            ),
          );
}

/// The Kabyle translation of one ayah: image pieces flowing right-to-left
/// like text (same layout as the original sheets).
class KabyleTranslationImages extends StatelessWidget {
  const KabyleTranslationImages({
    super.key,
    required this.riwaya,
    required this.surah,
    required this.ayah,
    required this.parts,
    this.height = 32,
    this.background,
    this.dark,
  });

  final Riwaya riwaya;
  final int surah;
  final int ayah;
  final int parts;
  final double height;

  /// Colour behind the images (defaults to the page colour).
  final Color? background;

  /// Force light/dark rendering (defaults to the current theme).
  final bool? dark;

  /// Inverts colours but keeps alpha (transparent stays transparent).
  static const ColorFilter _invert = ColorFilter.matrix(<double>[
    -1, 0, 0, 0, 255, //
    0, -1, 0, 0, 255, //
    0, 0, -1, 0, 255, //
    0, 0, 0, 1, 0,
  ]);

  static String _pad(int n) => n.toString().padLeft(3, '0');

  /// Hosted URL of an image part (Firebase Hosting, deployed by
  /// deploy_web.sh; not bundled with the app).
  static String urlOf(Riwaya riwaya, int surah, int ayah, int part) =>
      '${ApiConstants.berberTranslateUrlAssets}assets/data/'
      'translate_kabyle_image_${riwaya.name}/translate_${_pad(surah)}/'
      '${_pad(ayah)}_$part.jpg';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4 * height / 18,
        runSpacing: 2 * height / 18,
        children: [
          for (int i = 0; i < parts; i++)
            _image(context, urlOf(riwaya, surah, ayah, i)),
        ],
      ),
    );
  }

  /// The images are streamed from the hosting and cached on the device
  /// (on the web, the browser caches them). They are black text on white:
  /// multiply them with the background so the white disappears (on Night,
  /// the same on inverted colours, which gives white text on the dark
  /// background).
  Widget _image(BuildContext context, String url) {
    final bg = background ?? Theme.of(context).colorScheme.primaryContainer;
    final dark = this.dark ?? ThemeController.instance.isDarkMode;
    final tint = dark
        ? Color.from(alpha: 1, red: 1 - bg.r, green: 1 - bg.g, blue: 1 - bg.b)
        : bg;
    Widget image = CachedNetworkImage(
      imageUrl: url,
      height: height,
      color: tint,
      colorBlendMode: BlendMode.multiply,
      // Keep the line height while loading so the layout does not jump.
      placeholder: (_, __) => SizedBox(height: height, width: height * 2),
      errorWidget: (_, __, ___) => const SizedBox.shrink(),
    );
    if (dark) image = ColorFiltered(colorFilter: _invert, child: image);
    return image;
  }
}
