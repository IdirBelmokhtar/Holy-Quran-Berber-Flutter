import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../controllers/riwaya_controller.dart';
import '../warsh/warsh_audio.dart';
import 'learn_player.dart';

/// Bottom bar of the Translation screen: start "listen & learn", or control
/// the running session (verse, part, previous / play-pause / next / stop).
class LearnBar extends StatelessWidget {
  const LearnBar({super.key, required this.onStart});

  /// Starts learning from the first verse of the shown surah.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.secondary;
    final learn = LearnPlayer.instance;

    Widget iconButton(IconData icon, String tooltip, VoidCallback onTap) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: fg),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .15),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Obx(() {
          if (learn.preparing.value) {
            return SizedBox(
              height: 48,
              child: Center(
                child: SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                ),
              ),
            );
          }
          if (!learn.active.value) {
            return Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onStart,
                    icon: Icon(Icons.play_arrow_rounded, color: fg),
                    label: Text(
                      'learnStart'.tr,
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 15,
                        color: fg,
                      ),
                    ),
                  ),
                ),
                Text(
                  '${learn.mode.value.labelKey.tr} · ×${learn.repeat.value}',
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 11,
                    color: fg.withValues(alpha: .8),
                  ),
                ),
                iconButton(
                  Icons.tune_rounded,
                  'learnSettings'.tr,
                  () => Get.bottomSheet(
                    const LearnSettingsSheet(),
                    isScrollControlled: true,
                  ),
                ),
              ],
            );
          }
          final step = learn.current.value;
          return Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step == null
                          ? ''
                          : step.ayah == 0
                          ? 'basmala'.tr
                          : '${'ayah'.tr} ${step.ayah}',
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: fg,
                      ),
                    ),
                    Text(
                      step?.part == LearnPart.kabyle
                          ? 'ⵣ ${'kabylePart'.tr}'
                          : 'arabicPart'.tr,
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 11,
                        color: fg.withValues(alpha: .8),
                      ),
                    ),
                  ],
                ),
              ),
              iconButton(
                Icons.skip_next_rounded,
                'next_ayah'.tr,
                learn.nextVerse,
              ),
              iconButton(
                learn.playing.value
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_fill_rounded,
                'listenRecitation'.tr,
                learn.togglePlay,
              ),
              iconButton(
                Icons.skip_previous_rounded,
                'prev_ayah'.tr,
                learn.previousVerse,
              ),
              iconButton(Icons.stop_rounded, 'cancel'.tr, learn.stop),
            ],
          );
        }),
      ),
    );
  }
}

/// Options: what to play for each verse, how many times, and the reciter.
class LearnSettingsSheet extends StatelessWidget {
  const LearnSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    final learn = LearnPlayer.instance;

    Text title(String key) => Text(
      key.tr,
      style: TextStyle(
        fontFamily: 'kufi',
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: ink,
      ),
    );

    return Material(
      color: scheme.primaryContainer,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: .5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                title('learnSettings'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final m in LearnMode.values)
                      ChoiceChip(
                        label: Text(
                          m.labelKey.tr,
                          style: const TextStyle(fontFamily: 'kufi'),
                        ),
                        selected: learn.mode.value == m,
                        onSelected: (_) => learn.setMode(m),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                title('learnRepeat'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in LearnPlayer.repeatChoices)
                      ChoiceChip(
                        label: Text('×$r'),
                        selected: learn.repeat.value == r,
                        onSelected: (_) => learn.setRepeat(r),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                title('reciter'),
                const SizedBox(height: 6),
                if (RiwayaController.instance.isWarsh)
                  Wrap(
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
                  )
                else
                  Text(
                    ReadersConstants
                        .activeAyahReaders[AudioCtrl
                            .instance
                            .state
                            .ayahReaderIndex
                            .value]
                        .name,
                    style: TextStyle(fontFamily: 'kufi', color: ink),
                  ),
                const SizedBox(height: 8),
                Text(
                  'learnSettingsHint'.tr,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 12,
                    color: ink.withValues(alpha: .7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
