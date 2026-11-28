import 'package:flutter/material.dart';

/// Calligraphic surah name (with the word "سورة" by default) drawn with the `surah-name-v4` font bundled in
/// quran_library (MIT). The glyph is scaled to fit [height] and/or [width],
/// like an image would be.
class SurahNameText extends StatelessWidget {
  const SurahNameText({
    super.key,
    required this.number,
    required this.color,
    this.height,
    this.width,
    this.withSurahWord = true,
  });

  /// Surah number, 1..114.
  final int number;
  final Color color;
  final double? height;
  final double? width;

  /// Show the word "سورة" before the name (e.g. سورة البقرة).
  final bool withSurahWord;

  @override
  Widget build(BuildContext context) {
    final safeNumber = number.clamp(1, 114);
    return SizedBox(
      height: height,
      width: width,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          'surah${safeNumber.toString().padLeft(3, '0')}'
          '${withSurahWord ? 'surah-icon' : ''}',
          textDirection: TextDirection.rtl,
          style: TextStyle(
            color: color,
            fontFamily: 'surah-name-v4',
            package: 'quran_library',
            fontSize: 100,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
