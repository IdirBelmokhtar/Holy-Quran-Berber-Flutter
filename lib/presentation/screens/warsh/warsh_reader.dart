import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../core/widgets/basmala_text.dart';
import '../../../core/widgets/surah_name_text.dart';
import '../../../core/widgets/tab_bar_widget.dart';
import '../../../core/widgets/theme_change.dart';
import '../quran_page/quran.dart';
import 'warsh_audio.dart';
import 'warsh_ayah_menu.dart';
import 'warsh_ayah_sheet.dart';
import 'warsh_controller.dart';
import 'warsh_data.dart';

/// The Warsh Mushaf reader (data and fonts from the original Android app).
class WarshReader extends StatelessWidget {
  const WarshReader({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = WarshController.instance;
    final scheme = Theme.of(context).colorScheme;
    return Obx(() {
      if (!ctrl.ready.value) {
        return Scaffold(
          backgroundColor: scheme.primaryContainer,
          body: Center(child: CircularProgressIndicator(color: scheme.primary)),
        );
      }
      return Scaffold(
        backgroundColor: scheme.primaryContainer,
        body: Stack(
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: PageView.builder(
                controller: ctrl.pageController,
                itemCount: WarshQuran.pageCount,
                onPageChanged: ctrl.onPageChanged,
                itemBuilder: (_, i) => WarshPage(pageNumber: i + 1),
              ),
            ),
            Obx(
              () => AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: ctrl.showControls.value
                    ? Align(
                        key: const ValueKey('controls'),
                        alignment: Alignment.topCenter,
                        child: SafeArea(
                          bottom: false,
                          child: TabBarWidget(
                            showMenu: true,
                            isCenterChild: true,
                            isNotification: false,
                            centerChild: const _TopTitle(),
                            settingOnTap: () => Get.bottomSheet(
                              const _WarshSettingsSheet(),
                              isScrollControlled: true,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            Obx(() {
              return ctrl.showControls.value
                  ? const Align(
                      alignment: Alignment.bottomCenter,
                      child: _BottomBar(),
                    )
                  : const SizedBox.shrink();
            }),
          ],
        ),
      );
    });
  }
}

class _TopTitle extends StatelessWidget {
  const _TopTitle();

  @override
  Widget build(BuildContext context) {
    final ctrl = WarshController.instance;
    final color = Theme.of(context).colorScheme.secondary;
    return Obx(() {
      final page = ctrl.quran!.pages[ctrl.currentPage.value - 1];
      final first = page.first;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SurahNameText(number: first.surah, color: color, height: 26),
          const SizedBox(width: 10),
          Text(
            '${'juz'.tr} ${first.juz}',
            style: TextStyle(
              fontFamily: 'kufi',
              fontSize: 13,
              color: color.withValues(alpha: .85),
            ),
          ),
        ],
      );
    });
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget button(IconData icon, String tooltip, VoidCallback onTap) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: scheme.surface.withValues(alpha: .25),
        ),
        icon: Icon(icon, color: scheme.secondary),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
        ),
        child: Row(
          children: [
            button(
              Icons.format_list_bulleted_rounded,
              'quran_sorah'.tr,
              () => Get.bottomSheet(
                const _WarshIndexSheet(),
                isScrollControlled: true,
              ),
            ),
            Expanded(
              child: Obx(
                () => Text(
                  '${'page'.tr} ${WarshController.instance.currentPage.value}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 14,
                    color: scheme.secondary,
                  ),
                ),
              ),
            ),
            button(
              Icons.search_rounded,
              'search_word'.tr,
              () => Get.bottomSheet(
                const _WarshSearchSheet(),
                isScrollControlled: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One Mushaf page: surah headers, Basmala and the flowing ayah text.
class WarshPage extends StatefulWidget {
  const WarshPage({super.key, required this.pageNumber});

  final int pageNumber;

  @override
  State<WarshPage> createState() => _WarshPageState();
}

class _WarshPageState extends State<WarshPage> {
  /// One long-press recognizer per ayah, kept across rebuilds (rebuilding
  /// must not drop the recognizer of the finger that is still down).
  final Map<int, LongPressGestureRecognizer> _recognizers = {};

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    super.dispose();
  }

  LongPressGestureRecognizer _recognizerFor(WarshAyah a) {
    return _recognizers.putIfAbsent(
      a.id,
      () =>
          LongPressGestureRecognizer()
            ..onLongPressStart = (d) => _showMenu(a, d.globalPosition),
    );
  }

  /// Consecutive ayahs of the same surah on this page.
  List<List<WarshAyah>> _groups(List<WarshAyah> ayahs) {
    final groups = <List<WarshAyah>>[];
    for (final a in ayahs) {
      if (groups.isEmpty || groups.last.last.surah != a.surah) {
        groups.add([a]);
      } else {
        groups.last.add(a);
      }
    }
    return groups;
  }

  /// Long-press on an ayah: highlight it and show the ayah menu above it
  /// (same behaviour and look as the Hafs reader).
  void _showMenu(WarshAyah ayah, Offset position) {
    final ctrl = WarshController.instance;
    HapticFeedback.selectionClick();
    ctrl.selected.value = ayah;
    BotToast.showAttachedWidget(
      target: position,
      verticalOffset: 30.0,
      horizontalOffset: 0.0,
      preferDirection: PreferDirection.topCenter,
      animationDuration: const Duration(milliseconds: 150),
      animationReverseDuration: const Duration(milliseconds: 150),
      onClose: () => ctrl.selected.value = null,
      attachedBuilder: (cancel) => WarshAyahMenu(ayah: ayah, cancel: cancel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = WarshController.instance;
    final scheme = Theme.of(context).colorScheme;
    final ayahs = ctrl.quran!.pages[widget.pageNumber - 1];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Tap: clear the selection, otherwise show/hide the controls.
      onTap: () => ctrl.selected.value != null
          ? ctrl.selected.value = null
          : ctrl.toggleControls(),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Obx(() {
            final selected = ctrl.selected.value;
            final groups = _groups(ayahs);
            final textWidth = constraints.maxWidth - 2 * _hPadding;
            final textHeight =
                constraints.maxHeight - _topPadding - _bottomPadding;
            final fit = _fitPage(
              groups,
              width: textWidth,
              height: textHeight,
              font: ctrl.font.value,
              preferredSize: ctrl.fontSize.value,
            );
            final textStyle = TextStyle(
              fontFamily: ctrl.font.value,
              fontSize: fit.fontSize,
              height: fit.lineHeight,
              color: scheme.inversePrimary,
            );
            final markerColor = scheme.primary == scheme.inversePrimary
                ? scheme.surface
                : scheme.primary;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: _hPadding),
              child: Column(
                children: [
                  const SizedBox(height: _topPadding),
                  Expanded(
                    child: _PageFrame(
                      enabled: fit.centered,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final group in groups) ...[
                            if (group.first.ayah == 1)
                              _SurahHeader(group.first.surah),
                            Text.rich(
                              TextSpan(
                                children: [
                                  for (final a in group)
                                    ..._ayahSpans(
                                      a,
                                      isSelected: selected?.id == a.id,
                                      markerColor: markerColor,
                                      highlight: scheme.surface.withValues(
                                        alpha: .3,
                                      ),
                                    ),
                                ],
                              ),
                              textAlign: fit.centered
                                  ? TextAlign.center
                                  : TextAlign.justify,
                              textDirection: TextDirection.rtl,
                              style: textStyle,
                            ),
                            const SizedBox(height: _groupGap),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: _bottomPadding,
                    child: Center(
                      child: Text(
                        '${widget.pageNumber}',
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 13,
                          color: scheme.inversePrimary.withValues(alpha: .6),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // Page layout (like a printed Mushaf page).
  static const double _hPadding = 16;
  static const double _topPadding = 60;
  static const double _bottomPadding = 40;
  static const double _groupGap = 6;

  /// Horizontal space taken by [_PageFrame] (borders + paddings).
  static const double _frameInset = 2 * (2.5 + 4 + 1.2 + 14);
  static const double _minLineHeight = 1.85;
  static const double _maxLineHeight = 2.9;

  /// Height of a surah header (banner + Basmala), see [_SurahHeader].
  static double _headerHeight(int surah) =>
      _SurahHeader.bannerBlock + (surah == 9 ? 0 : _SurahHeader.basmalaBlock);

  /// Picks the font size and line height so the page text fills the
  /// available area edge to edge (justified, top to bottom). Short pages
  /// (e.g. the first two) keep the preferred size and are centred.
  _PageFit _fitPage(
    List<List<WarshAyah>> groups, {
    required double width,
    required double height,
    required String font,
    required double preferredSize,
  }) {
    final key = '${widget.pageNumber}|$width|$height|$font|$preferredSize';
    if (_fitKey == key && _fit != null) return _fit!;

    double fixed = 0;
    for (final g in groups) {
      if (g.first.ayah == 1) fixed += _headerHeight(g.first.surah);
      fixed += _groupGap;
    }
    // Small safety margin so rounding never makes the page overflow.
    final textArea = height - fixed - 10;

    double measure(double size, double lineHeight, {double? maxWidth}) {
      double total = 0;
      for (final g in groups) {
        final painter = TextPainter(
          text: TextSpan(
            text: g.map((a) => '${a.text.trimRight()} ').join(),
            style: TextStyle(
              fontFamily: font,
              fontSize: size,
              height: lineHeight,
            ),
          ),
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
        )..layout(maxWidth: maxWidth ?? width);
        total += painter.height;
        painter.dispose();
      }
      return total;
    }

    final maxSize = preferredSize * 1.25;
    double lo = 12, hi = maxSize;
    if (measure(hi, _minLineHeight) <= textArea) {
      lo = hi;
    } else {
      for (int i = 0; i < 12; i++) {
        final mid = (lo + hi) / 2;
        if (measure(mid, _minLineHeight) <= textArea) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
    }

    _PageFit result;
    final used = measure(lo, _minLineHeight);
    if (lo >= maxSize - .01 && used < textArea * .75) {
      // Short page (e.g. Al-Fatiha): larger text filling ~60% of the
      // height, centred, like the opening pages of a printed Mushaf.
      const shortLineHeight = 2.3;
      final target = textArea * .6;
      double sLo = preferredSize, sHi = preferredSize * 1.6;
      for (int i = 0; i < 12; i++) {
        final mid = (sLo + sHi) / 2;
        if (measure(mid, shortLineHeight, maxWidth: width - _frameInset) <=
            target) {
          sLo = mid;
        } else {
          sHi = mid;
        }
      }
      result = _PageFit(sLo, shortLineHeight, centered: true);
    } else {
      // Spread the lines over the whole height.
      final lineHeight = (_minLineHeight * textArea / used).clamp(
        _minLineHeight,
        _maxLineHeight,
      );
      result = _PageFit(lo, lineHeight * .995, centered: false);
    }
    _fitKey = key;
    _fit = result;
    return result;
  }

  String? _fitKey;
  _PageFit? _fit;

  @override
  void reassemble() {
    _fitKey = null; // recompute the layout after a hot reload
    super.reassemble();
  }

  List<InlineSpan> _ayahSpans(
    WarshAyah a, {
    required bool isSelected,
    required Color markerColor,
    required Color highlight,
  }) {
    final recognizer = _recognizerFor(a);
    final text = a.text.trimRight();
    final body = text.length > 1 ? text.substring(0, text.length - 1) : text;
    final marker = text.length > 1 ? text.substring(text.length - 1) : '';
    final bg = isSelected ? highlight : null;
    return [
      TextSpan(
        text: body,
        recognizer: recognizer,
        style: TextStyle(backgroundColor: bg),
      ),
      TextSpan(
        text: '$marker ',
        recognizer: recognizer,
        style: TextStyle(color: markerColor, backgroundColor: bg),
      ),
    ];
  }
}

/// Thin double frame around the opening pages (like a printed Mushaf).
class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(color: scheme.primary, width: 2.5),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(color: scheme.surface, width: 1.2),
        ),
        child: child,
      ),
    );
  }
}

class _PageFit {
  const _PageFit(this.fontSize, this.lineHeight, {required this.centered});

  final double fontSize;
  final double lineHeight;
  final bool centered;
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader(this.surah);

  /// Fixed heights, used to fit the page text around the header.
  static const double bannerBlock = 44 + 8 + 4;
  static const double basmalaBlock = 14 + 36;

  final int surah;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  QuranController.instance.surahBannerPath,
                  height: 44,
                  fit: BoxFit.fill,
                  width: double.infinity,
                ),
                SurahNameText(
                  number: surah,
                  color: scheme.inversePrimary,
                  height: 32,
                ),
              ],
            ),
          ),
          if (surah != 9)
            GestureDetector(
              onTap: () => WarshAyahSheet.show(surah, 0),
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: SizedBox(
                  height: 36,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: BasmalaText(
                      surahNumber: surah,
                      color: scheme.inversePrimary,
                      width: 200,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .85,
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Surah and juz index of the Warsh Mushaf.
class _WarshIndexSheet extends StatelessWidget {
  const _WarshIndexSheet();

  @override
  Widget build(BuildContext context) {
    final ctrl = WarshController.instance;
    final quran = ctrl.quran!;
    final ink = Theme.of(context).hintColor;
    final scheme = Theme.of(context).colorScheme;
    final juzFirstPage = <int, int>{};
    for (final a in quran.ayahs) {
      juzFirstPage.putIfAbsent(a.juz, () => a.page);
    }

    void open(int page) {
      ctrl.jumpToPage(page);
      Get.back();
    }

    return DefaultTabController(
      length: 2,
      child: _SheetFrame(
        title: 'quran_sorah'.tr,
        child: Column(
          children: [
            TabBar(
              labelColor: ink,
              indicatorColor: scheme.surface,
              labelStyle: const TextStyle(fontFamily: 'kufi', fontSize: 14),
              tabs: [
                Tab(text: 'quran_sorah'.tr),
                Tab(text: 'allJuz'.tr),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView.builder(
                    itemCount: quran.surahs.length,
                    itemBuilder: (_, i) {
                      final s = quran.surahs[i];
                      return ListTile(
                        onTap: () => open(s.firstPage),
                        leading: CircleAvatar(
                          backgroundColor: scheme.surface.withValues(alpha: .2),
                          child: Text(
                            '${s.number}',
                            style: TextStyle(color: ink, fontSize: 13),
                          ),
                        ),
                        title: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SurahNameText(
                            number: s.number,
                            color: ink,
                            height: 30,
                          ),
                        ),
                        subtitle: Text(
                          '${'aya_count'.tr}: ${s.ayahCount}',
                          style: TextStyle(
                            fontFamily: 'kufi',
                            fontSize: 12,
                            color: ink.withValues(alpha: .7),
                          ),
                        ),
                        trailing: Text(
                          '${s.firstPage}',
                          style: TextStyle(color: ink.withValues(alpha: .7)),
                        ),
                      );
                    },
                  ),
                  ListView(
                    children: [
                      for (final e in juzFirstPage.entries)
                        ListTile(
                          onTap: () => open(e.value),
                          leading: CircleAvatar(
                            backgroundColor: scheme.surface.withValues(
                              alpha: .2,
                            ),
                            child: Text(
                              '${e.key}',
                              style: TextStyle(color: ink, fontSize: 13),
                            ),
                          ),
                          title: Text(
                            '${'juz'.tr} ${e.key}',
                            style: TextStyle(fontFamily: 'kufi', color: ink),
                          ),
                          trailing: Text(
                            '${e.value}',
                            style: TextStyle(color: ink.withValues(alpha: .7)),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarshSearchSheet extends StatefulWidget {
  const _WarshSearchSheet();

  @override
  State<_WarshSearchSheet> createState() => _WarshSearchSheetState();
}

class _WarshSearchSheetState extends State<_WarshSearchSheet> {
  List<WarshAyah> _results = const [];

  @override
  Widget build(BuildContext context) {
    final ctrl = WarshController.instance;
    final ink = Theme.of(context).hintColor;
    final scheme = Theme.of(context).colorScheme;
    return _SheetFrame(
      title: 'search_word'.tr,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              autofocus: true,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: 'search_word'.tr,
                filled: true,
                fillColor: scheme.surface.withValues(alpha: .12),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (q) =>
                  setState(() => _results = ctrl.quran!.search(q)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: _results.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: scheme.surface.withValues(alpha: .3),
              ),
              itemBuilder: (_, i) {
                final a = _results[i];
                return ListTile(
                  onTap: () {
                    Get.back();
                    ctrl.jumpToPage(a.page);
                    WarshAyahSheet.show(a.surah, a.ayah);
                  },
                  title: Text(
                    a.text,
                    textDirection: TextDirection.rtl,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: ctrl.font.value,
                      fontSize: 20,
                      height: 1.7,
                      color: scheme.inversePrimary,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      SurahNameText(number: a.surah, color: ink, height: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${'ayah'.tr} ${a.ayah} · ${'page'.tr} ${a.page}',
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 12,
                          color: ink.withValues(alpha: .7),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WarshSettingsSheet extends StatelessWidget {
  const _WarshSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final ctrl = WarshController.instance;
    final ink = Theme.of(context).hintColor;
    final scheme = Theme.of(context).colorScheme;
    return _SheetFrame(
      title: 'setting'.tr,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Text(
            'textSize'.tr,
            style: TextStyle(fontFamily: 'kufi', fontSize: 15, color: ink),
          ),
          Obx(
            () => Slider(
              value: ctrl.fontSize.value,
              min: 16,
              max: 40,
              divisions: 24,
              activeColor: scheme.primary,
              label: ctrl.fontSize.value.round().toString(),
              onChanged: ctrl.setFontSize,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Row(
              children: [
                for (final f in WarshController.fonts)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ctrl.setFont(f),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(14),
                          ),
                          border: Border.all(
                            color: ctrl.font.value == f
                                ? scheme.surface
                                : scheme.surface.withValues(alpha: .25),
                            width: ctrl.font.value == f ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          'بِسْمِ اِ۬للَّهِ',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: f,
                            fontSize: 24,
                            color: scheme.inversePrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'reciter'.tr,
            style: TextStyle(fontFamily: 'kufi', fontSize: 15, color: ink),
          ),
          const SizedBox(height: 6),
          Obx(
            () => Wrap(
              spacing: 8,
              children: [
                for (final r in WarshReciter.values)
                  ChoiceChip(
                    label: Text(
                      r.nameKey.tr,
                      style: const TextStyle(fontFamily: 'kufi'),
                    ),
                    selected: WarshAudio.instance.reciter.value == r,
                    onSelected: (_) => WarshAudio.instance.setReciter(r),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const ThemeChange(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
