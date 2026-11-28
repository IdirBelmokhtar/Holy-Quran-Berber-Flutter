import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/constants/svg_constants.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/share/verse_share.dart';
import '../../controllers/riwaya_controller.dart';
import 'warsh_audio.dart';
import 'warsh_ayah_sheet.dart';
import 'warsh_bookmarks.dart';
import 'warsh_controller.dart';
import 'warsh_data.dart';

/// Floating menu shown above a Warsh ayah on long-press - same look as the
/// Hafs ayah menu: Kabyle translation, tafsir, listen, bookmark, share.
class WarshAyahMenu extends StatelessWidget {
  const WarshAyahMenu({super.key, required this.ayah, required this.cancel});

  final WarshAyah ayah;
  final VoidCallback cancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    final audio = WarshAudio.instance;

    Widget divider() => Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: scheme.surface.withValues(alpha: .6),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: .95),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          border: Border.all(
            width: 2,
            color: scheme.primary.withValues(alpha: .5),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Kabyle translation (Warsh images + voice)
            CustomButton(
              width: 90,
              iconWidget: Text(
                'ⵣ ${'amazigh'.tr}',
                style: TextStyle(
                  fontSize: 12,
                  color: ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                cancel();
                WarshAyahSheet.show(ayah.surah, ayah.ayah);
              },
            ),
            divider(),
            // Tafsir al-Muyassar (Warsh numbering)
            CustomButton(
              width: 30,
              isCustomSvgColor: true,
              svgPath: SvgPath.svgTafsirIcon,
              svgColor: ink,
              onPressed: () {
                cancel();
                WarshAyahSheet.show(ayah.surah, ayah.ayah, initialTab: 1);
              },
            ),
            divider(),
            // Recitation of this ayah
            Obx(
              () => CustomButton(
                width: 30,
                isCustomSvgColor: true,
                svgPath:
                    audio.isPlaying(
                      ayah.surah,
                      ayah.ayah,
                      WarshAudioKind.recitation,
                    )
                    ? SvgPath.svgPauseArrow
                    : SvgPath.svgPlayArrow,
                svgColor: ink,
                onPressed: () async {
                  final ok = await audio.toggle(
                    ayah.surah,
                    ayah.ayah,
                    WarshAudioKind.recitation,
                  );
                  if (!ok) {
                    Get.snackbar(
                      'ⵣ',
                      'recitationNotAvailable'.tr,
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 2),
                    );
                  }
                },
              ),
            ),
            divider(),
            // Bookmark (Warsh bookmarks, separate from Hafs)
            Obx(
              () => CustomButton(
                width: 30,
                isCustomSvgColor: true,
                svgPath: WarshBookmarks.instance.isSaved(ayah.surah, ayah.ayah)
                    ? SvgPath.svgBookmarkIcon2
                    : SvgPath.svgBookmarkIcon,
                svgColor: ink,
                onPressed: () {
                  final saved = WarshBookmarks.instance.toggle(
                    surah: ayah.surah,
                    ayah: ayah.ayah,
                    page: ayah.page,
                  );
                  cancel();
                  Get.snackbar(
                    'ⵣ',
                    saved ? 'addBookmark'.tr : 'deletedBookmark'.tr,
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                  );
                },
              ),
            ),
            divider(),
            CustomButton(
              width: 30,
              isCustomSvgColor: true,
              svgPath: SvgPath.svgShareIcon,
              svgColor: ink,
              onPressed: () {
                cancel();
                VerseShare.showOptions(
                  SharedVerse(
                    riwaya: Riwaya.warsh,
                    surah: ayah.surah,
                    ayah: ayah.ayah,
                    text: ayah.text,
                    font: WarshController.instance.font.value,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
