import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app_info/flutter_app_info.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../../core/widgets/app_logo.dart';
import '../../controllers/riwaya_controller.dart';
import '../about_app/about_app.dart';
import '../more/more_screen.dart';
import '../quran_page/quran.dart';
import '../surah_audio/surah_audio.dart';
import '../translation/page_translation_panel.dart';
import '../translation/translation_screen.dart';
import '../warsh/warsh_reader.dart';
import '../warsh/warsh_saved_screen.dart';

/// The app's main destinations, in menu order.
///
/// Data-driven so new destinations (e.g. Translation) can be added later.
enum ShellTab { read, translation, listen, saved, settings }

extension ShellTabInfo on ShellTab {
  String get labelKey => switch (this) {
    ShellTab.read => 'tabRead',
    ShellTab.translation => 'translation',
    ShellTab.listen => 'tabListen',
    ShellTab.saved => 'tabSaved',
    ShellTab.settings => 'setting',
  };

  IconData get icon => switch (this) {
    ShellTab.read => Icons.menu_book_rounded,
    ShellTab.translation => Icons.translate_rounded,
    ShellTab.listen => Icons.headphones_rounded,
    ShellTab.saved => Icons.bookmarks_rounded,
    ShellTab.settings => Icons.tune_rounded,
  };
}

/// Owns the current destination and is the single entry point for
/// navigating between them (never push a second reader/audio screen).
class MainShellController extends GetxController {
  static MainShellController get instance =>
      GetInstance().putOrFind(() => MainShellController());

  final List<ShellTab> tabs = ShellTab.values;
  final Rx<ShellTab> current = ShellTab.read.obs;

  /// Destinations are built on first visit, then kept alive.
  final RxSet<ShellTab> visited = <ShellTab>{ShellTab.read}.obs;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  bool get isOnRead => current.value == ShellTab.read;

  void openMenu() => scaffoldKey.currentState?.openDrawer();

  void closeMenu() {
    if (scaffoldKey.currentState?.isDrawerOpen ?? false) {
      scaffoldKey.currentState?.closeDrawer();
    }
  }

  void select(ShellTab tab) {
    visited.add(tab);
    current.value = tab;
  }

  /// Shows the Quran reader, optionally at [page] (1-based Mushaf page).
  void openRead({int? page}) {
    select(ShellTab.read);
    if (page != null) _jumpWhenReady(page);
  }

  void openListen() => select(ShellTab.listen);

  void _jumpWhenReady(int page, [int attempt = 0]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ready = QuranLibrary.quranCtrl.quranPagesController.hasClients;
      if (ready || attempt >= 20) {
        QuranController.instance.changeSurahListOnTap(page);
      } else {
        Future.delayed(
          const Duration(milliseconds: 100),
          () => _jumpWhenReady(page, attempt + 1),
        );
      }
    });
  }

  /// Android back: from another destination go to Read; from Read leave.
  void handleBack() {
    if (!isOnRead) {
      select(ShellTab.read);
    } else {
      SystemNavigator.pop();
    }
  }
}

/// Root screen: the current destination full screen, plus a side menu.
class MainShell extends StatelessWidget {
  MainShell({super.key});

  final shell = MainShellController.instance;

  Widget _page(ShellTab tab) {
    switch (tab) {
      case ShellTab.read:
        // Each riwaya has its own Mushaf (and its own Kabyle data).
        final reader = Obx(
          () => RiwayaController.instance.isWarsh
              ? const WarshReader()
              : QuranHome(),
        );
        // Wide screens (iPad landscape, desktop web): Mushaf + the Kabyle
        // translation of the open page side by side.
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 900) return reader;
            final panelWidth = (constraints.maxWidth * .36).clamp(320.0, 460.0);
            return Row(
              children: [
                Expanded(child: reader),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: panelWidth,
                  child: const PageTranslationPanel(),
                ),
              ],
            );
          },
        );
      case ShellTab.translation:
        return const TranslationScreen();
      case ShellTab.listen:
        return const AudioScreen();
      case ShellTab.saved:
        // Bookmarks follow the riwaya (numbering differs).
        return Obx(
          () => RiwayaController.instance.isWarsh
              ? const WarshSavedScreen()
              : const KhatmahBookmarksScreen(asTab: true),
        );
      case ShellTab.settings:
        return const MoreScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.handleBack();
      },
      child: Scaffold(
        key: shell.scaffoldKey,
        // Opened only from the ☰ button, so page swipes never open it.
        drawerEnableOpenDragGesture: false,
        drawer: const AppMenuDrawer(),
        body: Obx(
          () => IndexedStack(
            index: shell.tabs.indexOf(shell.current.value),
            children: [
              for (final tab in shell.tabs)
                shell.visited.contains(tab)
                    ? _page(tab)
                    : const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The ☰ button shown in each destination's top bar.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key, this.color, this.background});

  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'menu'.tr,
      child: GestureDetector(
        onTap: MainShellController.instance.openMenu,
        child: Container(
          height: 40,
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background ?? scheme.surface.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.all(Radius.circular(14)),
          ),
          child: Icon(
            Icons.menu_rounded,
            size: 24,
            color: color ?? scheme.secondary,
          ),
        ),
      ),
    );
  }
}

class AppMenuDrawer extends StatelessWidget {
  const AppMenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = MainShellController.instance;
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    String version = '';
    try {
      version = AppInfo.of(context).package.version.toString();
    } catch (_) {}

    Widget item({
      required IconData icon,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Material(
          color: selected
              ? scheme.surface.withValues(alpha: .22)
              : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          child: InkWell(
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: ink, size: 24),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 16,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Drawer(
      backgroundColor: scheme.primaryContainer,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: const BorderRadius.all(Radius.circular(20)),
              ),
              child: Column(
                children: [
                  const AppLogo(size: 64),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'appName'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: scheme.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(
                () => ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    for (final tab in shell.tabs)
                      item(
                        icon: tab.icon,
                        label: tab.labelKey.tr,
                        selected: shell.current.value == tab,
                        onTap: () {
                          shell.closeMenu();
                          shell.select(tab);
                        },
                      ),
                    Divider(
                      indent: 24,
                      endIndent: 24,
                      color: scheme.surface.withValues(alpha: .4),
                    ),
                    item(
                      icon: Icons.info_outline_rounded,
                      label: 'aboutApp'.tr,
                      selected: false,
                      onTap: () {
                        shell.closeMenu();
                        Get.to(() => const AboutApp());
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (version.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  version,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 12,
                    color: ink.withValues(alpha: .6),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
