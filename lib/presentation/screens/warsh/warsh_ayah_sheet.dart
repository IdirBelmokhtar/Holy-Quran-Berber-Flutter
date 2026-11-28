import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/utils/constants/api_constants.dart';
import '../../../core/widgets/surah_name_text.dart';
import '../../controllers/theme_controller.dart';
import 'warsh_audio.dart';
import 'warsh_controller.dart';
import 'warsh_data.dart';

/// Ayah details for the Warsh reader (Warsh numbering), merging the
/// original Android sheet and the Hafs one: Kabyle translation (images +
/// voice), Tafsir al-Muyassar, recitation, copy.
///
/// [ayah] 0 is the Basmala of [surah].
class WarshAyahSheet extends StatefulWidget {
  const WarshAyahSheet({
    super.key,
    required this.surah,
    required this.ayah,
    this.initialTab = 0,
  });

  final int surah;
  final int ayah;

  /// 0 = translation, 1 = tafsir.
  final int initialTab;

  static Future<void> show(int surah, int ayah, {int initialTab = 0}) {
    return Get.bottomSheet(
      WarshAyahSheet(surah: surah, ayah: ayah, initialTab: initialTab),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<WarshAyahSheet> createState() => _WarshAyahSheetState();
}

class _WarshAyahSheetState extends State<WarshAyahSheet> {
  static const _imageFolder = 'assets/data/translate_kabyle_image_warsh';
  static const double _imgHeight = 32;

  /// White background -> transparent; ink -> black (light) or white (dark).
  static const ColorFilter _darkFilter = ColorFilter.matrix(<double>[
    0, 0, 0, 0, 255, //
    0, 0, 0, 0, 255, //
    0, 0, 0, 0, 255, //
    -1, 0, 0, 0, 255,
  ]);
  static const ColorFilter _lightFilter = ColorFilter.matrix(<double>[
    0, 0, 0, 0, 0, //
    0, 0, 0, 0, 0, //
    0, 0, 0, 0, 0, //
    -1, 0, 0, 0, 255,
  ]);

  final audio = WarshAudio.instance;
  late int _ayah = widget.ayah;

  WarshQuran get _quran => WarshController.instance.quran!;

  String _pad(int n) => n.toString().padLeft(3, '0');

  String _imagePath(int part) {
    final path =
        '$_imageFolder/translate_${_pad(widget.surah)}/${_pad(_ayah)}_$part.jpg';
    return GetPlatform.isWeb
        ? path
        : ApiConstants.berberTranslateUrlAssets + path;
  }

  int get _lastAyah => _quran.surah(widget.surah).ayahCount;

  @override
  void dispose() {
    audio.stop();
    super.dispose();
  }

  Future<void> _go(int ayah) async {
    await audio.stop();
    setState(() => _ayah = ayah);
  }

  Future<void> _toggle(WarshAudioKind kind) async {
    final ok = await audio.toggle(widget.surah, _ayah, kind);
    if (!ok) {
      Get.snackbar(
        'ⵣ',
        kind == WarshAudioKind.kabyle
            ? 'voiceNotAvailable'.tr
            : 'recitationNotAvailable'.tr,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    final ctrl = WarshController.instance;
    final ayahData = _ayah == 0 ? null : _quran.ayahOf(widget.surah, _ayah);

    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .88,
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
                // Header: surah, ayah, previous / next
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'prev_ayah'.tr,
                        onPressed: _ayah > 0 ? () => _go(_ayah - 1) : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                        color: ink,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            SurahNameText(
                              number: widget.surah,
                              color: ink,
                              height: 30,
                            ),
                            Text(
                              _ayah == 0 ? 'basmala'.tr : '${'ayah'.tr} $_ayah',
                              style: TextStyle(
                                fontFamily: 'kufi',
                                fontSize: 13,
                                color: ink.withValues(alpha: .7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'next_ayah'.tr,
                        onPressed: _ayah < _lastAyah
                            ? () => _go(_ayah + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                        color: ink,
                      ),
                    ],
                  ),
                ),
                if (ayahData != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Obx(
                      () => Text(
                        ayahData.text,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: ctrl.font.value,
                          fontSize: ctrl.fontSize.value,
                          height: 1.9,
                          color: scheme.inversePrimary,
                        ),
                      ),
                    ),
                  ),
                // Audio: recitation + Kabyle voice
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Obx(
                    () => Row(
                      children: [
                        if (ayahData != null) ...[
                          Expanded(
                            child: _AudioButton(
                              icon: Icons.play_arrow_rounded,
                              label: 'listenRecitation'.tr,
                              playing: audio.isPlaying(
                                widget.surah,
                                _ayah,
                                WarshAudioKind.recitation,
                              ),
                              onTap: () => _toggle(WarshAudioKind.recitation),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: _AudioButton(
                            icon: Icons.record_voice_over_rounded,
                            label: 'kabyleVoice'.tr,
                            playing: audio.isPlaying(
                              widget.surah,
                              _ayah,
                              WarshAudioKind.kabyle,
                            ),
                            onTap: () => _toggle(WarshAudioKind.kabyle),
                          ),
                        ),
                        if (ayahData != null) ...[
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'copy'.tr,
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: ayahData.text),
                              );
                              Get.snackbar(
                                'ⵣ',
                                'copyAyah'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                duration: const Duration(seconds: 2),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                TabBar(
                  labelColor: ink,
                  unselectedLabelColor: ink.withValues(alpha: .55),
                  indicatorColor: scheme.surface,
                  labelStyle: const TextStyle(fontFamily: 'kufi', fontSize: 14),
                  tabs: [
                    Tab(text: 'kabyleTranslation'.tr),
                    Tab(text: 'tafseer'.tr),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [_translationTab(ink), _tafsirTab(ink, scheme)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _translationTab(Color ink) {
    final parts = _quran.kabyleImageParts(widget.surah, _ayah);
    if (parts == 0) {
      return Center(
        child: Text(
          'noTranslationImage'.tr,
          style: TextStyle(fontFamily: 'kufi', color: ink),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      // Each image is one piece of the translation line: flow them
      // right-to-left like text (same layout as the Hafs sheet).
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Wrap(
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4 * _imgHeight / 18,
          runSpacing: 2 * _imgHeight / 18,
          children: [
            for (int i = 0; i < parts; i++)
              ColorFiltered(
                colorFilter: ThemeController.instance.isDarkMode
                    ? _darkFilter
                    : _lightFilter,
                child: _image(_imagePath(i)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tafsirTab(Color ink, ColorScheme scheme) {
    return FutureBuilder<Map<String, String>>(
      future: WarshTafsir.load(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return Center(
            child: CircularProgressIndicator(color: scheme.primary),
          );
        }
        final text = snap.data!['${widget.surah}:$_ayah'] ?? '';
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'tafsirMuyassar'.tr,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: ink.withValues(alpha: .7),
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(
                text,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'naskh',
                  fontSize: 19,
                  height: 1.8,
                  color: scheme.inversePrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _image(String path) {
    if (GetPlatform.isWeb) {
      return Image.asset(
        path,
        height: _imgHeight,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    return CachedNetworkImage(
      imageUrl: path,
      height: _imgHeight,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => const SizedBox(
        width: 32,
        height: _imgHeight,
        child: Center(
          child: SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}

class _AudioButton extends StatelessWidget {
  const _AudioButton({
    required this.icon,
    required this.label,
    required this.playing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.secondary,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      ),
      onPressed: onTap,
      icon: Icon(playing ? Icons.stop_rounded : icon),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: const TextStyle(fontFamily: 'kufi')),
      ),
    );
  }
}
