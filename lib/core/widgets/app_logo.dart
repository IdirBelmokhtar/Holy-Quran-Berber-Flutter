import 'package:flutter/material.dart';

/// The app's own logo (open Quran on a stand).
///
/// Without [color] the logo keeps its original colors; with [color] it is
/// drawn as a single-color silhouette (useful on colored backgrounds).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size, this.color});

  static const String path = 'assets/images/logo_mark.png';

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: size,
      height: size,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
    );
  }
}
