import 'package:flutter/material.dart';
import 'package:flutter_app_info/flutter_app_info.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import '../../../core/utils/constants/extensions/share_app_extension.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/language_list.dart';
import '../../../core/widgets/theme_change.dart';
import '../about_app/about_app.dart';
import '../main_shell/main_shell.dart';
import 'riwaya_picker.dart';

/// Settings: app-wide preferences and information.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primaryContainer,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              children: [
                MenuButton(
                  color: Theme.of(context).colorScheme.secondary,
                  background: scheme.primary,
                ),
                const Gap(12),
                Text(
                  'setting'.tr,
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
            const Gap(16),
            const _Header(),
            const Gap(24),
            Text(
              'riwaya'.tr,
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).hintColor,
              ),
            ),
            const Gap(8),
            const RiwayaPicker(),
            const Gap(24),
            const LanguageList(),
            const Gap(24),
            const ThemeChange(),
            const Gap(24),
            _Section(
              children: [
                _Item(
                  icon: Icons.info_outline_rounded,
                  title: 'aboutApp'.tr,
                  onTap: () => Get.to(() => const AboutApp()),
                ),
                _Item(
                  icon: Icons.ios_share_rounded,
                  title: 'shareApp'.tr,
                  onTap: () async => await shareApp(),
                ),
                _Item(
                  icon: Icons.article_outlined,
                  title: 'licenses'.tr,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'appName'.tr,
                    applicationIcon: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: AppLogo(size: 56),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    String version = '';
    try {
      version = AppInfo.of(context).package.version.toString();
    } catch (_) {}
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: const BorderRadius.all(Radius.circular(24)),
          ),
          child: const AppLogo(size: 64),
        ),
        const Gap(12),
        Text(
          'appName'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'kufi',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).hintColor,
          ),
        ),
        if (version.isNotEmpty)
          Text(
            version,
            style: TextStyle(
              fontFamily: 'kufi',
              fontSize: 12,
              color: Theme.of(context).hintColor.withValues(alpha: .6),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: .08),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: scheme.surface.withValues(alpha: .3),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).hintColor;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const Gap(14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 16,
                  color: color,
                ),
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: color.withValues(alpha: .5),
            ),
          ],
        ),
      ),
    );
  }
}
