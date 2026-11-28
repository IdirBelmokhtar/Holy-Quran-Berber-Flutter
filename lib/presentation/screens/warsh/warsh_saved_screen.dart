import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/surah_name_text.dart';
import '../main_shell/main_shell.dart';
import 'warsh_bookmarks.dart';
import 'warsh_controller.dart';
import 'warsh_data.dart';

/// "Saved" screen for Warsh: the saved Warsh ayahs (Warsh numbering).
class WarshSavedScreen extends StatelessWidget {
  const WarshSavedScreen({super.key});

  void _open(WarshBookmark b) {
    final warsh = WarshController.instance;
    MainShellController.instance.select(ShellTab.read);
    warsh.jumpToPage(b.page);
    final ayah = warsh.quran?.ayahOf(b.surah, b.ayah);
    if (ayah != null) warsh.selected.value = ayah;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    final bookmarks = WarshBookmarks.instance;
    final warsh = WarshController.instance;

    return Scaffold(
      backgroundColor: scheme.primaryContainer,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  MenuButton(
                    color: scheme.secondary,
                    background: scheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'tabSaved'.tr,
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                final items = bookmarks.items.toList();
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_border_rounded,
                            size: 56,
                            color: ink.withValues(alpha: .4),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'noSavedAyahs'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'kufi',
                              fontSize: 15,
                              color: ink.withValues(alpha: .7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final ready = warsh.ready.value;
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final b = items[i];
                    final WarshAyah? ayah = ready
                        ? warsh.quran!.ayahOf(b.surah, b.ayah)
                        : null;
                    return Material(
                      color: scheme.surface.withValues(alpha: .12),
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      child: InkWell(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                        onTap: () => _open(b),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  SurahNameText(
                                    number: b.surah,
                                    color: ink,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${'ayah'.tr} ${b.ayah} · ${'page'.tr} ${b.page}',
                                    style: TextStyle(
                                      fontFamily: 'kufi',
                                      fontSize: 12,
                                      color: ink.withValues(alpha: .75),
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'delete'.tr,
                                    onPressed: () => bookmarks.remove(b),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: ink.withValues(alpha: .7),
                                    ),
                                  ),
                                ],
                              ),
                              if (ayah != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text(
                                    ayah.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontFamily: warsh.font.value,
                                      fontSize: 20,
                                      height: 1.8,
                                      color: scheme.inversePrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
