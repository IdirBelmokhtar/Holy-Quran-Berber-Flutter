import 'package:flutter/material.dart';

/// The Basmala drawn with the `bismillah` font bundled in quran_library (MIT),
/// using the same glyph strings as the library's own Basmala widget.
class BasmalaText extends StatelessWidget {
  const BasmalaText({
    super.key,
    required this.surahNumber,
    required this.color,
    this.width,
  });

  final int surahNumber;
  final Color color;
  final double? width;

  String get _glyphs {
    if (surahNumber == 2) return 'ﲚﲛﲞﲤ';
    if (surahNumber == 95 || surahNumber == 97) return 'ﭗﲫﲮﲴ';
    return 'ﲪﲫﲮﲴ';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          _glyphs,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'bismillah',
            package: 'quran_library',
            fontSize: 50,
            height: 1.4,
            color: color,
          ),
        ),
      ),
    );
  }
}
