part of '../../../quran.dart';

extension QuranGetters on QuranController {
  /// -------- [Getter] ----------

  List<List<AyahModel>> getCurrentPageAyahsSeparatedForBasmalah(
    int pageIndex,
  ) => QuranLibrary.quranCtrl.state.pages[pageIndex]
      .splitBetween((f, s) => f.ayahNumber > s.ayahNumber)
      .toList();

  List<AyahModel> getPageAyahsByIndex(int pageIndex) =>
      QuranLibrary.quranCtrl.state.pages[pageIndex];

  /// will return the surah number of the first ayahs..
  /// even if the page contains another surah..
  /// if you wanna get the last's ayah's surah information
  /// you can use [ayahs.last].
  int getSurahNumberFromPage(int pageNumber) => QuranLibrary.quranCtrl.surahs
      .firstWhere(
        (s) => s.ayahs.firstWhereOrNull((a) => a.page == pageNumber) != null,
      )
      .surahNumber;

  SurahModel getCurrentSurahByPage(int pageNumber) => QuranLibrary()
      .getCurrentSurahDataByPageNumber(pageNumber: pageNumber + 1);

  SurahModel getSurahDataByAyah(AyahModel ayah) =>
      QuranLibrary().getCurrentSurahDataByAyah(ayah: ayah);

  SurahModel getSurahDataByAyahUQ(int ayah) => QuranLibrary()
      .getCurrentSurahDataByAyahUniqueNumber(ayahUniqueNumber: ayah);

  AyahModel getJuzByPage(int page) =>
      QuranLibrary().getJuzByPageNumber(pageNumber: page);

  List<AyahModel> get currentPageAyahs =>
      state.pages[state.currentPageNumber.value - 1];

  RxBool getCurrentJuzNumber(int juzNum) =>
      getJuzByPage(state.currentPageNumber.value).juz - 1 == juzNum
      ? true.obs
      : false.obs;

  PreloadPageController getPageController(BuildContext context) {
    // Always one page per item: two facing pages are shown by the book
    // spread layout (BookSpreadView), never by a half-width viewport.
    const bool isWideDesktop = false;
    const double targetFraction = 1.0;

    log(
      'getPageController: isDesktop=${GetPlatform.isDesktop}, isWideDesktop=$isWideDesktop, '
      'targetFraction=$targetFraction',
      name: 'QuranCtrl',
    );

    // إذا لم يكن لدينا عملاء (أول إنشاء) أو تغيّرت القيمة، أعد إنشاء المتحكم
    final bool needsNewController =
        !QuranLibrary.quranCtrl.quranPagesController.hasClients ||
        (QuranLibrary.quranCtrl.quranPagesController.viewportFraction !=
            targetFraction);

    if (needsNewController) {
      // حافظ على الفهرس الحالي للصفحة
      // استخدم الصفحة من الـ controller إذا كان له clients،
      // وإلا استخدم state.currentPageNumber أو القيمة المحفوظة في التخزين
      int currentIndex;
      if (QuranLibrary.quranCtrl.quranPagesController.hasClients) {
        final double? p = QuranLibrary.quranCtrl.quranPagesController.page;
        currentIndex = (p != null)
            ? p.round()
            : state.currentPageNumber.value - 1;
      } else if (state.currentPageNumber.value > 0) {
        // The open page (kept up to date by both layouts).
        currentIndex = state.currentPageNumber.value - 1;
      } else {
        // First build: the saved page index.
        currentIndex = state.box.read(MSTART_PAGE) ?? 0;
      }
      currentIndex = currentIndex.clamp(0, 603);

      final oldController = QuranLibrary.quranCtrl.quranPagesController;
      QuranLibrary.quranCtrl.quranPagesController = PreloadPageController(
        initialPage: currentIndex,
        keepPage: kIsWeb || GetPlatform.isDesktop,
        viewportFraction: targetFraction,
      );

      // تخلّص من المتحكم القديم بعد الإطار لتجنّب تعارضات التثبيت
      if (oldController != QuranLibrary.quranCtrl.quranPagesController) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            oldController.dispose();
          } catch (_) {
            // تجاهل أي أخطاء تصريف إن كان قد صُرّف سابقًا
          }
        });
      }
    }
    return QuranLibrary.quranCtrl.quranPagesController;
  }

  /// Page controller of the two-page (book spread) layout, starting on the
  /// spread of the open page. Recreated whenever it is not attached (first
  /// build, or coming back from the one-page layout).
  PreloadPageController spreadPageController() {
    final existing = state.spreadController;
    if (existing != null && existing.hasClients) return existing;
    final controller = PreloadPageController(
      initialPage: BookSpread.spreadOf(state.currentPageNumber.value),
    );
    state.spreadController = controller;
    if (existing != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          existing.dispose();
        } catch (_) {}
      });
    }
    return controller;
  }

  // PageController get pageController {
  //   return state.quranPageController = PageController(
  //     viewportFraction:
  //         (Responsive.isDesktop(Get.context!) && Get.context!.isLandscape)
  //         ? 1 / 2
  //         : 1,
  //     initialPage: state.box.read(MSTART_PAGE) ?? 0,
  //     keepPage: true,
  //   );
  // }

  ScrollController get surahController {
    final suraNumber =
        getCurrentSurahByPage(state.currentPageNumber.value).surahNumber - 1;
    if (state.surahController == null) {
      state.surahController = ScrollController(
        initialScrollOffset: state.surahItemHeight * suraNumber,
      );
    }
    return state.surahController!;
  }

  ScrollController get juzController {
    if (state.juzListController == null) {
      state.juzListController = ScrollController(
        initialScrollOffset:
            state.surahItemHeight *
            getJuzByPage(state.currentPageNumber.value).juz,
      );
    }
    return state.juzListController!;
  }

  Color get backgroundColor => state.backgroundPickerColor.value == 0xfffaf7f3
      ? Get.theme.colorScheme.surfaceContainer
      : ThemeController.instance.isDarkMode
      ? Get.theme.colorScheme.surfaceContainer
      : Color(state.backgroundPickerColor.value);

  String get surahBannerPath {
    if (themeCtrl.isBlueMode) {
      return SvgPath.svgSurahBanner1;
    } else if (themeCtrl.isBrownMode) {
      return SvgPath.svgSurahBanner2;
    } else if (themeCtrl.isOldMode) {
      return SvgPath.svgSurahBanner4;
    } else {
      return SvgPath.svgSurahBanner3;
    }
  }
}
