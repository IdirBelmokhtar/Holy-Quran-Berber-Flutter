import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:quran_library/quran_library.dart';

import '../../../core/widgets/kabyle_translation_images.dart';
import '../../../core/widgets/surah_name_text.dart';
import '../../controllers/riwaya_controller.dart';
import '../main_shell/main_shell.dart';
import '../quran_page/quran.dart';
import '../warsh/warsh_audio.dart';
import '../warsh/warsh_ayah_sheet.dart';
import '../warsh/warsh_controller.dart';

/// One verse of the Translation screen (riwaya-independent).
class _Verse {
  const _Verse(this.ayah, this.text);

  /// 0 = Basmala.
  final int ayah;
  final String text;
}

/// Verse-by-verse Arabic + Kabyle translation, for the selected riwaya.
class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  static const _surahKey = 'TRANSLATION_SURAH';
  static const _hafsVoiceFolder = 'translate_kabyle_voix_hafs';

  final _box = GetStorage();
  final _scroll = ScrollController();
  late int _surah = (_box.read<int>(_surahKey) ?? 1).clamp(1, 114);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _setSurah(int surah) {
    setState(() => _surah = surah);
    _box.write(_surahKey, surah);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Verses of [_surah] in [riwaya] numbering (+ Basmala when it has a
  /// translation of its own).
  List<_Verse> _verses(Riwaya riwaya, Map<String, int> parts) {
    final verses = <_Verse>[];
    if ((parts['$_surah:0'] ?? 0) > 0) {
      verses.add(const _Verse(0, ''));
    }
    if (riwaya == Riwaya.warsh) {
      final quran = WarshController.instance.quran;
      if (quran == null) return verses;
      for (final a in quran.ayahs.where((a) => a.surah == _surah)) {
        verses.add(_Verse(a.ayah, a.text));
      }
    } else {
      final surah = QuranLibrary.quranCtrl.surahs[_surah - 1];
      for (final a in surah.ayahs) {
        verses.add(_Verse(a.ayahNumber, a.text));
      }
    }
    return verses;
  }

  Future<void> _toggleVoice(Riwaya riwaya, int ayah) async {
    final audio = WarshAudio.instance;
    final ok = riwaya == Riwaya.warsh
        ? await audio.toggle(_surah, ayah, WarshAudioKind.kabyle)
        : await audio.toggleFile(_hafsVoiceFolder, _surah, ayah);
    if (!ok) {
      Get.snackbar(
        'ⵣ',
        'voiceNotAvailable'.tr,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  bool _isPlaying(Riwaya riwaya, int ayah) {
    final audio = WarshAudio.instance;
    return riwaya == Riwaya.warsh
        ? audio.isPlaying(_surah, ayah, WarshAudioKind.kabyle)
        : audio.isPlayingFile(_hafsVoiceFolder, _surah, ayah);
  }

  void _openDetails(Riwaya riwaya, _Verse v) {
    if (riwaya == Riwaya.warsh) {
      WarshAyahSheet.show(_surah, v.ayah);
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => BerberTranslateSheet(
          surahNum: _surah,
          ayahNum: v.ayah == 0 ? 1 : v.ayah,
          ayahTextNormal: v.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return Scaffold(
      backgroundColor: scheme.primaryContainer,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final riwaya = RiwayaController.instance.current.value;
          // Warsh text needs the Warsh data to be loaded.
          final warshReady = WarshController.instance.ready.value;
          return Column(
            children: [
              _Header(
                surah: _surah,
                riwaya: riwaya,
                onPickSurah: () async {
                  final picked = await Get.bottomSheet<int>(
                    _SurahPicker(current: _surah),
                    isScrollControlled: true,
                  );
                  if (picked != null) _setSurah(picked);
                },
              ),
              Expanded(
                child: riwaya == Riwaya.warsh && !warshReady
                    ? Center(
                        child: CircularProgressIndicator(color: scheme.primary),
                      )
                    : FutureBuilder<Map<String, int>>(
                        future: KabyleImageIndex.of(riwaya),
                        builder: (_, snap) {
                          if (!snap.hasData) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: scheme.primary,
                              ),
                            );
                          }
                          final parts = snap.data!;
                          final verses = _verses(riwaya, parts);
                          return ListView.separated(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
                            itemCount: verses.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => _VerseCard(
                              riwaya: riwaya,
                              surah: _surah,
                              verse: verses[i],
                              parts: parts['$_surah:${verses[i].ayah}'] ?? 0,
                              ink: ink,
                              isPlaying: () =>
                                  _isPlaying(riwaya, verses[i].ayah),
                              onVoice: () =>
                                  _toggleVoice(riwaya, verses[i].ayah),
                              onDetails: () => _openDetails(riwaya, verses[i]),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.surah,
    required this.riwaya,
    required this.onPickSurah,
  });

  final int surah;
  final Riwaya riwaya;
  final VoidCallback onPickSurah;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          MenuButton(color: scheme.secondary, background: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'translation'.tr,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                Text(
                  riwaya.nameKey.tr,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 12,
                    color: ink.withValues(alpha: .7),
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: scheme.primary,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            child: InkWell(
              borderRadius: const BorderRadius.all(Radius.circular(14)),
              onTap: onPickSurah,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SurahNameText(
                      number: surah,
                      color: scheme.secondary,
                      height: 26,
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.expand_more_rounded, color: scheme.secondary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({
    required this.riwaya,
    required this.surah,
    required this.verse,
    required this.parts,
    required this.ink,
    required this.isPlaying,
    required this.onVoice,
    required this.onDetails,
  });

  final Riwaya riwaya;
  final int surah;
  final _Verse verse;
  final int parts;
  final Color ink;
  final bool Function() isPlaying;
  final VoidCallback onVoice;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final font = riwaya == Riwaya.warsh
        ? WarshController.instance.font.value
        : 'uthmanic2';
    final cardColor = Color.alphaBlend(
      scheme.surface.withValues(alpha: .10),
      scheme.primaryContainer,
    );
    return Material(
      color: cardColor,
      borderRadius: const BorderRadius.all(Radius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(
                    verse.ayah == 0 ? 'basmala'.tr : '${verse.ayah}',
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 12,
                      color: scheme.secondary,
                    ),
                  ),
                ),
                const Spacer(),
                Obx(
                  () => IconButton(
                    tooltip: 'kabyleVoice'.tr,
                    onPressed: onVoice,
                    icon: Icon(
                      // Reads the playing state reactively.
                      WarshAudio.instance.playingKey.value != null &&
                              isPlaying()
                          ? Icons.stop_circle_rounded
                          : Icons.record_voice_over_rounded,
                      color: ink,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'kabyleTranslation'.tr,
                  onPressed: onDetails,
                  icon: Icon(Icons.open_in_full_rounded, color: ink, size: 20),
                ),
              ],
            ),
            if (verse.ayah != 0)
              Text(
                verse.text,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: font,
                  fontSize: 22,
                  height: 1.9,
                  color: scheme.inversePrimary,
                ),
              ),
            if (parts > 0) ...[
              Divider(color: scheme.surface.withValues(alpha: .35)),
              KabyleTranslationImages(
                riwaya: riwaya,
                surah: surah,
                ayah: verse.ayah,
                parts: parts,
                height: 30,
                background: cardColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SurahPicker extends StatelessWidget {
  const _SurahPicker({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return Material(
      color: scheme.primaryContainer,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: SafeArea(
          top: false,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 130,
              mainAxisExtent: 64,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 114,
            itemBuilder: (_, i) {
              final n = i + 1;
              final selected = n == current;
              return Material(
                color: selected
                    ? scheme.primary
                    : scheme.surface.withValues(alpha: .12),
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                child: InkWell(
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                  onTap: () => Get.back(result: n),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SurahNameText(
                        number: n,
                        color: selected ? scheme.secondary : ink,
                        height: 28,
                      ),
                      Text(
                        '$n',
                        style: TextStyle(
                          fontSize: 11,
                          color: (selected ? scheme.secondary : ink).withValues(
                            alpha: .7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
