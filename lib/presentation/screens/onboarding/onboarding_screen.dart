import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/services/languages/app_constants.dart';
import '../../../core/services/notifications_helper.dart';
import '../../../core/services/languages/localization_controller.dart';
import '../../../core/widgets/app_logo.dart';
import '../main_shell/main_shell.dart';
import '../more/riwaya_picker.dart';

/// Short introduction shown once at first launch: welcome, interface
/// language, riwaya, how to use the translation and learn mode.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const _doneKey = 'ONBOARDING_DONE';

  static bool get isDone => GetStorage().read<bool>(_doneKey) ?? false;

  static void markDone() => GetStorage().write(_doneKey, true);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;
  static const _count = 4;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _count - 1) {
      _pages.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    OnboardingScreen.markDone();
    Get.offAll(() => MainShell());
    NotifyHelper().requistPermissions();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return Scaffold(
      backgroundColor: scheme.primaryContainer,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  'skip'.tr,
                  style: TextStyle(fontFamily: 'kufi', color: ink),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [
                  _WelcomePage(),
                  _LanguagePage(),
                  _RiwayaPage(),
                  _HowToPage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  for (int i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      width: i == _index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? scheme.primary
                            : scheme.surface.withValues(alpha: .5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.secondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 14,
                      ),
                    ),
                    onPressed: _next,
                    child: Text(
                      _index == _count - 1 ? 'start'.tr : 'next'.tr,
                      style: const TextStyle(fontFamily: 'kufi', fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.title, this.subtitle, required this.child});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).hintColor;
    // Centred vertically; scrolls on small screens.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              child,
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 10),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 15,
                    height: 1.6,
                    color: ink.withValues(alpha: .8),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PageFrame(
      title: 'appName'.tr,
      subtitle: 'onboardWelcome'.tr,
      child: Padding(
        padding: EdgeInsets.zero,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: const BorderRadius.all(Radius.circular(36)),
          ),
          child: const AppLogo(size: 120),
        ),
      ),
    );
  }
}

class _LanguagePage extends StatelessWidget {
  const _LanguagePage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return GetBuilder<LocalizationController>(
      builder: (loc) => _PageFrame(
        title: 'appLang'.tr,
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < AppConstants.languages.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Material(
                    color: loc.selectedIndex == i
                        ? scheme.surface.withValues(alpha: .2)
                        : scheme.surface.withValues(alpha: .06),
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                        side: BorderSide(
                          color: loc.selectedIndex == i
                              ? scheme.surface
                              : scheme.surface.withValues(alpha: .25),
                          width: loc.selectedIndex == i ? 2 : 1,
                        ),
                      ),
                      onTap: () async {
                        loc.setSelectedIndex(i);
                        await loc.changeLangOnTap(i);
                      },
                      leading: Icon(
                        loc.selectedIndex == i
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: ink,
                      ),
                      title: Text(
                        AppConstants.languages[i].languageName,
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 16,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RiwayaPage extends StatelessWidget {
  const _RiwayaPage();

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'chooseRiwaya'.tr,
      subtitle: 'chooseRiwayaHint'.tr,
      child: const Padding(padding: EdgeInsets.zero, child: RiwayaPicker()),
    );
  }
}

class _HowToPage extends StatelessWidget {
  const _HowToPage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;

    Widget tip(IconData icon, String key) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: const BorderRadius.all(Radius.circular(14)),
            ),
            child: Icon(icon, color: scheme.secondary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              key.tr,
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 15,
                height: 1.5,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );

    return _PageFrame(
      title: 'onboardHowTitle'.tr,
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            tip(Icons.touch_app_rounded, 'onboardTipLongPress'),
            tip(Icons.translate_rounded, 'onboardTipTranslation'),
            tip(Icons.headphones_rounded, 'onboardTipLearn'),
            tip(Icons.menu_rounded, 'onboardTipMenu'),
          ],
        ),
      ),
    );
  }
}
