import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Small visual states used across the app (loading, empty search, ...).
enum StatusVisualType { loading, search, notFound, arrow, audio }

/// Lightweight, native replacement for the former Lottie animations.
Widget statusVisual(
  StatusVisualType type, {
  double? width,
  double? height,
  bool? isRepeat,
  Color? color,
}) {
  final size = height ?? width ?? 48.0;
  final tint = color ?? Get.theme.colorScheme.primary;
  switch (type) {
    case StatusVisualType.loading:
      return SizedBox(
        width: size * .6,
        height: size * .6,
        child: Center(
          child: SizedBox.square(
            dimension: (size * .45).clamp(14.0, 40.0),
            child: CircularProgressIndicator(strokeWidth: 2.5, color: tint),
          ),
        ),
      );
    case StatusVisualType.search:
      return _softIcon(Icons.manage_search_rounded, size, tint);
    case StatusVisualType.notFound:
      return _softIcon(Icons.search_off_rounded, size, tint);
    case StatusVisualType.arrow:
      return Icon(
        Icons.keyboard_double_arrow_down_rounded,
        size: size * .6,
        color: tint,
      );
    case StatusVisualType.audio:
      return _softIcon(Icons.headphones_rounded, size, tint);
  }
}

Widget _softIcon(IconData icon, double size, Color tint) {
  return SizedBox(
    width: size,
    height: size,
    child: Center(
      child: Icon(icon, size: size * .55, color: tint.withValues(alpha: .55)),
    ),
  );
}
