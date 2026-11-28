import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/widgets/kabyle_translation_images.dart';
import '../../../core/widgets/surah_name_text.dart';
import '../../../core/widgets/translator_credit.dart';
import '../../controllers/riwaya_controller.dart';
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
  final audio = WarshAudio.instance;
  late int _ayah = widget.ayah;

  WarshQuran get _quran => WarshController.instance.quran!;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KabyleTranslationImages(
            riwaya: Riwaya.warsh,
            surah: widget.surah,
            ayah: _ayah,
            parts: parts,
          ),
          const SizedBox(height: 16),
          const TranslatorCredit(),
        ],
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
