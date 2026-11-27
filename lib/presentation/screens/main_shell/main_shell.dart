import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../controllers/general/general_controller.dart';
import '../more/more_screen.dart';
import '../quran_page/quran.dart';
import '../surah_audio/surah_audio.dart';

/// The app's main destinations, in display order.
///
/// Data-driven so new destinations (e.g. Translation) can be added later.
enum ShellTab { read, listen, saved, more }

extension ShellTabInfo on ShellTab {
  String get labelKey => switch (this) {
    ShellTab.read => 'tabRead',
    ShellTab.listen => 'tabListen',
    ShellTab.saved => 'tabSaved',
    ShellTab.more => 'tabMore',
  };

  IconData get icon => switch (this) {
    ShellTab.read => Icons.menu_book_outlined,
    ShellTab.listen => Icons.headphones_outlined,
    ShellTab.saved => Icons.bookmarks_outlined,
    ShellTab.more => Icons.grid_view_outlined,
  };

  IconData get selectedIcon => switch (this) {
    ShellTab.read => Icons.menu_book_rounded,
    ShellTab.listen => Icons.headphones_rounded,
    ShellTab.saved => Icons.bookmarks_rounded,
    ShellTab.more => Icons.grid_view_rounded,
  };
}

/// Owns the selected tab and is the single entry point for navigating
/// between destinations (never push a second reader/audio screen).
class MainShellController extends GetxController {
  static MainShellController get instance =>
      GetInstance().putOrFind(() => MainShellController());

  final List<ShellTab> tabs = ShellTab.values;
  final Rx<ShellTab> current = ShellTab.read.obs;

  /// Tabs are built on first visit, then kept alive.
  final RxSet<ShellTab> visited = <ShellTab>{ShellTab.read}.obs;

  bool get isOnRead => current.value == ShellTab.read;

  void select(ShellTab tab) {
    visited.add(tab);
    current.value = tab;
  }

  /// Shows the Quran reader, optionally at [page] (same numbering as
  /// [QuranController.changeSurahListOnTap]).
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

  /// Android back: from another tab go to Read; from Read leave the app.
  void handleBack() {
    if (!isOnRead) {
      select(ShellTab.read);
    } else {
      SystemNavigator.pop();
    }
  }
}

class MainShell extends StatelessWidget {
  MainShell({super.key});

  final shell = MainShellController.instance;
  final general = GeneralController.instance;

  Widget _page(ShellTab tab) {
    switch (tab) {
      case ShellTab.read:
        return QuranHome();
      case ShellTab.listen:
        return const AudioScreen();
      case ShellTab.saved:
        return const KhatmahBookmarksScreen(asTab: true);
      case ShellTab.more:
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
      child: Obx(() {
        final theme = Theme.of(context);
        final wide = MediaQuery.sizeOf(context).width >= 600;
        // Immersive reading: hide navigation while the reader hides controls.
        final showNav = !(shell.isOnRead && !general.state.isShowControl.value);
        final selectedIndex = shell.tabs.indexOf(shell.current.value);

        final body = IndexedStack(
          index: selectedIndex,
          children: [
            for (final tab in shell.tabs)
              shell.visited.contains(tab)
                  ? _page(tab)
                  : const SizedBox.shrink(),
          ],
        );

        final navColors = (
          background: theme.colorScheme.primary,
          indicator: theme.colorScheme.surface.withValues(alpha: .35),
          selected: theme.colorScheme.secondary,
          unselected: theme.colorScheme.secondary.withValues(alpha: .65),
        );

        if (wide) {
          return Scaffold(
            backgroundColor: navColors.background,
            body: SafeArea(
              child: Row(
                children: [
                  if (showNav)
                    NavigationRail(
                      backgroundColor: navColors.background,
                      indicatorColor: navColors.indicator,
                      selectedIndex: selectedIndex,
                      labelType: NavigationRailLabelType.all,
                      selectedIconTheme: IconThemeData(
                        color: navColors.selected,
                      ),
                      unselectedIconTheme: IconThemeData(
                        color: navColors.unselected,
                      ),
                      selectedLabelTextStyle: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 12,
                        color: navColors.selected,
                      ),
                      unselectedLabelTextStyle: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 12,
                        color: navColors.unselected,
                      ),
                      onDestinationSelected: (i) => shell.select(shell.tabs[i]),
                      destinations: [
                        for (final tab in shell.tabs)
                          NavigationRailDestination(
                            icon: Icon(tab.icon),
                            selectedIcon: Icon(tab.selectedIcon),
                            label: Text(tab.labelKey.tr),
                          ),
                      ],
                    ),
                  Expanded(child: body),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: navColors.background,
          body: body,
          bottomNavigationBar: showNav
              ? NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: navColors.background,
                    indicatorColor: navColors.indicator,
                    height: 64,
                    labelTextStyle: WidgetStateProperty.resolveWith(
                      (states) => TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 12,
                        color: states.contains(WidgetState.selected)
                            ? navColors.selected
                            : navColors.unselected,
                      ),
                    ),
                    iconTheme: WidgetStateProperty.resolveWith(
                      (states) => IconThemeData(
                        color: states.contains(WidgetState.selected)
                            ? navColors.selected
                            : navColors.unselected,
                      ),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: (i) => shell.select(shell.tabs[i]),
                    destinations: [
                      for (final tab in shell.tabs)
                        NavigationDestination(
                          icon: Icon(tab.icon),
                          selectedIcon: Icon(tab.selectedIcon),
                          label: tab.labelKey.tr,
                        ),
                    ],
                  ),
                )
              : null,
        );
      }),
    );
  }
}
