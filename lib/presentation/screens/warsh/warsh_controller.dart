import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'warsh_data.dart';

/// State of the Warsh reader: data, current page, font and selection.
class WarshController extends GetxController {
  static WarshController get instance =>
      GetInstance().putOrFind(() => WarshController());

  static const _pageKey = 'WARSH_LAST_PAGE';
  static const _fontSizeKey = 'WARSH_FONT_SIZE';
  static const _fontKey = 'WARSH_FONT';

  /// Fonts from the original Android app (both show the ayah-number glyphs).
  static const fonts = ['warsh_qaloun', 'warsh_uthmanic'];

  final _box = GetStorage();

  WarshQuran? quran;
  final RxBool ready = false.obs;

  /// 1-based page currently shown.
  final RxInt currentPage = 1.obs;
  final RxDouble fontSize = 23.0.obs;
  final RxString font = fonts.first.obs;
  final Rxn<WarshAyah> selected = Rxn<WarshAyah>();
  final RxBool showControls = true.obs;

  late final PageController pageController;

  @override
  void onInit() {
    currentPage.value = (_box.read<int>(_pageKey) ?? 1).clamp(1, 604);
    fontSize.value = (_box.read<double>(_fontSizeKey) ?? 23.0).clamp(16, 40);
    final savedFont = _box.read<String>(_fontKey);
    if (savedFont != null && fonts.contains(savedFont)) font.value = savedFont;
    pageController = PageController(initialPage: currentPage.value - 1);
    WarshQuran.load().then((q) {
      quran = q;
      ready.value = true;
    });
    super.onInit();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) {
    currentPage.value = index + 1;
    selected.value = null;
    _box.write(_pageKey, currentPage.value);
  }

  /// Opens [page] (1-based).
  void jumpToPage(int page) {
    final target = page.clamp(1, 604) - 1;
    if (pageController.hasClients) {
      pageController.jumpToPage(target);
    } else {
      currentPage.value = target + 1;
      _box.write(_pageKey, currentPage.value);
    }
  }

  void jumpToSurah(int surah) {
    final q = quran;
    if (q != null) jumpToPage(q.surah(surah).firstPage);
  }

  void setFontSize(double value) {
    fontSize.value = value.clamp(16, 40);
    _box.write(_fontSizeKey, fontSize.value);
  }

  void setFont(String value) {
    font.value = value;
    _box.write(_fontKey, value);
  }

  void toggleControls() => showControls.value = !showControls.value;
}
