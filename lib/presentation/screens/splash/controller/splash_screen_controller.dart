part of '../splash.dart';

class SplashScreenController extends GetxController {
  static SplashScreenController get instance =>
      GetInstance().putOrFind(() => SplashScreenController());

  SplashState state = SplashState();

  @override
  void onInit() {
    _loadInitialData();
    startTime();
    Future.delayed(
      const Duration(milliseconds: 600),
    ).then((_) => state.containerAnimate.value = true);
    Future.delayed(const Duration(seconds: 3)).then((_) {
      state.containerHeight.value = Get.height;
      state.containerHHeight.value = Get.height;
      state.customWidget.value = 0;
    });
    Future.delayed(
      const Duration(milliseconds: 2800),
    ).then((_) => state.smallContainerHeight.value = Get.height);
    Future.delayed(
      const Duration(milliseconds: 2900),
    ).then((_) => state.secondSmallContainerHeight.value = Get.height);
    Future.delayed(
      const Duration(milliseconds: 2950),
    ).then((_) => state.thirdSmallContainerHeight.value = Get.height);
    super.onInit();
  }

  /// -------- [Methods] ----------

  Future<void> _loadInitialData() async {
    TafsirAndTranslateController.instance.loadTranslateValue();
    SettingsController.instance.loadLang();
    GeneralController.instance.getLastPageAndFontSize();
    QuranController.instance.loadSwitchValue();
    QuranController.instance.getLastPage();
    GeneralController.instance.updateGreeting();
  }

  Future startTime() async {
    await Future.delayed(const Duration(seconds: 1));
    state.animate.value = true;
    await Future.delayed(const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Get.offAll(
        // First launch: short introduction (language, riwaya, how to use).
        () => OnboardingScreen.isDone || RiwayaController.instance.hasChosen
            ? MainShell()
            : const OnboardingScreen(),
      ),
    );
  }

  Widget get customWidget {
    switch (state.customWidget.value) {
      case 0:
        return const LogoAndTitle();
      default:
        return const LogoAndTitle();
    }
  }
}
