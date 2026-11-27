import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/utils/constants/shared_preferences_constants.dart';
import '../../core/utils/helpers/app_themes.dart';

enum AppTheme { blue, brown, old, dark }

/// Holds the user's chosen theme and, optionally, follows the device:
/// when [followSystem] is on and the device is in dark mode, the dark theme
/// is shown; otherwise the chosen theme.
class ThemeController extends GetxController with WidgetsBindingObserver {
  static ThemeController get instance =>
      GetInstance().putOrFind(() => ThemeController());
  AppTheme? initialTheme;
  ThemeData? initialThemeData;

  /// The theme currently displayed (after applying [followSystem]).
  final Rx<AppTheme> _currentTheme = AppTheme.blue.obs;

  /// The theme picked by the user.
  final Rx<AppTheme> _selectedTheme = AppTheme.blue.obs;

  /// Switch to the dark theme automatically when the device is dark.
  final RxBool followSystem = false.obs;

  final box = GetStorage();

  @override
  void onInit() async {
    WidgetsBinding.instance.addObserver(this);
    followSystem.value = box.read(FOLLOW_SYSTEM_THEME) ?? false;
    _selectedTheme.value = await loadThemePreference();
    _apply();
    super.onInit();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangePlatformBrightness() {
    if (followSystem.value) _apply();
  }

  void checkTheme() {
    initialThemeData = themeDataOf(_effective(initialTheme ?? AppTheme.blue));
  }

  Future<AppTheme> loadThemePreference() async {
    String themeString = box.read(SET_THEME) ?? AppTheme.blue.toString();
    return initialTheme = AppTheme.values.firstWhere(
      (e) => e.toString() == themeString,
      orElse: () => AppTheme.blue,
    );
  }

  /// Chooses [theme] and saves it.
  void setTheme(AppTheme theme) {
    _selectedTheme.value = theme;
    box.write(SET_THEME, theme.toString());
    _apply();
  }

  void setFollowSystem(bool value) {
    followSystem.value = value;
    box.write(FOLLOW_SYSTEM_THEME, value);
    _apply();
  }

  AppTheme _effective(AppTheme selected) {
    final deviceDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    return followSystem.value && deviceDark ? AppTheme.dark : selected;
  }

  void _apply() {
    _currentTheme.value = _effective(_selectedTheme.value);
    Get.changeTheme(currentThemeData);
    Get.forceAppUpdate();
    update();
  }

  ThemeData get currentThemeData => themeDataOf(_currentTheme.value);

  /// The [ThemeData] of [theme] (used for previews).
  static ThemeData themeDataOf(AppTheme theme) {
    switch (theme) {
      case AppTheme.blue:
        return blueTheme;
      case AppTheme.brown:
        return brownTheme;
      case AppTheme.old:
        return oldTheme;
      case AppTheme.dark:
        return darkTheme;
    }
  }

  /// The theme shown on screen.
  AppTheme get currentTheme => _currentTheme.value;

  /// The theme chosen by the user (may differ when following the device).
  AppTheme get selectedTheme => _selectedTheme.value;

  bool get isBlueMode => _currentTheme.value == AppTheme.blue;
  bool get isBrownMode => _currentTheme.value == AppTheme.brown;
  bool get isOldMode => _currentTheme.value == AppTheme.old;
  bool get isDarkMode => _currentTheme.value == AppTheme.dark;
}
