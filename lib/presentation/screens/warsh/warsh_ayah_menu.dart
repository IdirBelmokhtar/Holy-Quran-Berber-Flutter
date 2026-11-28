import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/surah_name_text.dart';
import 'warsh_audio.dart';
import 'warsh_ayah_sheet.dart';
import 'warsh_controller.dart';
import 'warsh_data.dart';

/// Bar shown at the bottom of the Warsh reader while an ayah is selected
/// (long-press), like the toolbar of the original Android app:
/// Kabyle translation, tafsir, listen, copy, share, close.
class WarshAyahActionBar extends StatelessWidget {
  const WarshAyahActionBar({super.key, required this.ayah});

  final WarshAyah ayah;

  void _close() => WarshController.instance.selected.value = null;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.secondary;
    final audio = WarshAudio.instance;

    Widget content(IconData icon, String label, VoidCallback onTap) {
      return InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 24),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(fontFamily: 'kufi', fontSize: 11, color: fg),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget action(IconData icon, String label, VoidCallback onTap) =>
        Expanded(child: content(icon, label, onTap));

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  SurahNameText(number: ayah.surah, color: fg, height: 22),
                  const SizedBox(width: 8),
                  Text(
                    '${'ayah'.tr} ${ayah.ayah}',
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 13,
                      color: fg.withValues(alpha: .85),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'cancel'.tr,
                    visualDensity: VisualDensity.compact,
                    onPressed: _close,
                    icon: Icon(Icons.close_rounded, color: fg),
                  ),
                ],
              ),
              Row(
                children: [
                  action(
                    Icons.translate_rounded,
                    'translation'.tr,
                    () => WarshAyahSheet.show(ayah.surah, ayah.ayah),
                  ),
                  action(
                    Icons.menu_book_rounded,
                    'tafseer'.tr,
                    () => WarshAyahSheet.show(
                      ayah.surah,
                      ayah.ayah,
                      initialTab: 1,
                    ),
                  ),
                  Expanded(
                    child: Obx(
                      () => content(
                        audio.isPlaying(
                              ayah.surah,
                              ayah.ayah,
                              WarshAudioKind.recitation,
                            )
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        'listenRecitation'.tr,
                        () async {
                          final ok = await audio.toggle(
                            ayah.surah,
                            ayah.ayah,
                            WarshAudioKind.recitation,
                          );
                          if (!ok) {
                            Get.snackbar(
                              'ⵣ',
                              'recitationNotAvailable'.tr,
                              snackPosition: SnackPosition.TOP,
                              duration: const Duration(seconds: 2),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  action(Icons.copy_rounded, 'copy'.tr, () {
                    Clipboard.setData(ClipboardData(text: ayah.text));
                    Get.snackbar(
                      'ⵣ',
                      'copyAyah'.tr,
                      snackPosition: SnackPosition.TOP,
                      duration: const Duration(seconds: 2),
                    );
                  }),
                  action(Icons.ios_share_rounded, 'shareAyah'.tr, () {
                    SharePlus.instance.share(
                      ShareParams(
                        text: '﴿${ayah.text}﴾\n[${ayah.surah}:${ayah.ayah}]',
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
