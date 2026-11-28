import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Two facing Mushaf pages, like an open printed book: the odd page on the
/// right, the even page on the left (pages 1–2, 3–4, …).
///
/// Used by both readers (Warsh and Hafs) on tablets and desktop in
/// landscape, when the reading area is wider than it is tall.
class BookSpread {
  BookSpread._();

  static const int pageCount = 604;
  static const int spreadCount = pageCount ~/ 2;

  /// True while a reader shows two pages (the translation panel then lists
  /// the verses of both pages).
  static final RxBool active = false.obs;

  /// Whether a reader laid out in [constraints] should show two pages.
  static bool use(BuildContext context, BoxConstraints constraints) {
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return tablet &&
        constraints.maxWidth >= 800 &&
        constraints.maxWidth >= constraints.maxHeight;
  }

  /// Spread (0-based) holding the 1-based [page].
  static int spreadOf(int page) => (page.clamp(1, pageCount) - 1) ~/ 2;

  /// First (right-hand) 1-based page of [spread].
  static int firstPageOf(int spread) => spread * 2 + 1;

  /// Reports whether a reader currently shows two pages (after the frame,
  /// never during a build).
  static void report(bool spread) {
    if (active.value == spread) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => active.value = spread);
  }
}

/// One spread: [pageBuilder] builds each 1-based page. Each half is given a
/// portrait-sized [MediaQuery] so page layouts behave as on a phone/portrait
/// tablet, and the inner (spine) side has no safe-area padding.
class BookSpreadView extends StatelessWidget {
  const BookSpreadView({
    super.key,
    required this.spread,
    required this.pageBuilder,
    this.background,
  });

  final int spread;
  final Widget Function(int page) pageBuilder;

  /// Paper color behind the spine (defaults to the theme's page color).
  final Color? background;

  /// "5–6" for the spread holding [page].
  static String pagesLabel(int page) {
    final first = BookSpread.firstPageOf(BookSpread.spreadOf(page));
    return first + 1 <= BookSpread.pageCount ? '$first–${first + 1}' : '$first';
  }

  static const double _spineWidth = 14;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.inversePrimary;
    final right = BookSpread.firstPageOf(spread);
    final left = right + 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = (constraints.maxWidth - _spineWidth) / 2;
        final size = Size(halfWidth, constraints.maxHeight);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: halfWidth,
                child: _half(context, right, size, spineOnLeft: true),
              ),
              // The spine: a soft shadow where the two pages meet.
              Container(
                width: _spineWidth,
                color:
                    background ??
                    Theme.of(context).colorScheme.primaryContainer,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        ink.withValues(alpha: 0),
                        ink.withValues(alpha: .10),
                        ink.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: halfWidth,
                child: left <= BookSpread.pageCount
                    ? _half(context, left, size, spineOnLeft: false)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _half(
    BuildContext context,
    int page,
    Size size, {
    required bool spineOnLeft,
  }) {
    final mq = MediaQuery.of(context);
    EdgeInsets inner(EdgeInsets p) =>
        spineOnLeft ? p.copyWith(left: 0) : p.copyWith(right: 0);
    return MediaQuery(
      data: mq.copyWith(
        size: size,
        padding: inner(mq.padding),
        viewPadding: inner(mq.viewPadding),
      ),
      child: KeyedSubtree(
        key: ValueKey('page_$page'),
        child: pageBuilder(page),
      ),
    );
  }
}
