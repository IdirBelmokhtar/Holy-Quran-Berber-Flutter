import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:quran_berber/presentation/screens/main_shell/main_shell.dart';
import 'package:get/get.dart';

import '/core/utils/constants/extensions/bottom_sheet_extension.dart';
import '/core/utils/constants/extensions/svg_extensions.dart';
import '/core/utils/constants/svg_constants.dart';
import 'local_notification/notification_screen.dart';
import 'local_notification/widgets/notification_icon_widget.dart';
import 'settings_list.dart';

class TabBarWidget extends StatelessWidget {
  final bool isCenterChild;
  final Widget? centerChild;
  final bool? isQuranSetting;
  final bool isNotification;
  final void Function()? settingOnTap;

  /// Show the ☰ button that opens the app's side menu.
  final bool showMenu;
  const TabBarWidget({
    super.key,
    required this.isCenterChild,
    this.centerChild,
    this.isQuranSetting,
    required this.isNotification,
    this.settingOnTap,
    this.showMenu = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left button
                if (showMenu)
                  const MenuButton()
                else
                  _buildPillButton(
                    context,
                    isNotification
                        ? () => customBottomSheet(NotificationsScreen())
                        : null,
                    isNotification
                        ? const NotificationIconWidget(
                            isCurve: false,
                            iconHeight: 22,
                            padding: 0.0,
                          )
                        : const SizedBox(width: 40),
                  ),
                // Center child
                Expanded(
                  child: isCenterChild ? centerChild! : const SizedBox.shrink(),
                ),
                // Right button (settings)
                _buildPillButton(
                  context,
                  settingOnTap ??
                      () {
                        customBottomSheet(
                          SettingsList(isQuranSetting: isQuranSetting),
                        );
                      },
                  customSvgWithColor(
                    SvgPath.svgOptions,
                    height: 22.0,
                    width: 22.0,
                    color: Get.theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPillButton(
    BuildContext context,
    VoidCallback? onTap,
    Widget child,
  ) {
    // No action: keep the space (so the center stays centered) but no pill.
    if (onTap == null) return const SizedBox(width: 40, height: 40);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.2),
          borderRadius: const BorderRadius.all(Radius.circular(14)),
        ),
        child: child,
      ),
    );
  }
}
