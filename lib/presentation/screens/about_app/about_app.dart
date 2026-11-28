import 'package:quran_berber/core/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import '/core/utils/constants/extensions/alignment_rotated_extension.dart';
import '../../../core/utils/constants/extensions/extensions.dart';
import 'about_app_text.dart';
import 'sources_card.dart';
import 'user_options.dart';

class AboutApp extends StatelessWidget {
  const AboutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      appBar: AppBar(
        centerTitle: true,
        title: AppLogo(size: 50, color: Theme.of(context).colorScheme.primary),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Image.asset(
              'assets/icons/arrow_back.png',
              color: Theme.of(context).colorScheme.primary,
            ),
          ).rotatedRtlLayout(),
        ),
        leadingWidth: 56,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: context.customOrientation(
            ListView(
              children: [
                const Gap(32),
                AppLogo(
                  size: 200,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const Gap(32),
                const AboutAppText(),
                const Gap(16),
                const SourcesCard(),
                const Gap(16),
                const UserOptions(),
                const Gap(24),
              ],
            ),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: AppLogo(
                    size: 200,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const Gap(32),
                Expanded(
                  flex: 4,
                  child: ListView(
                    children: const [
                      AboutAppText(),
                      Gap(16),
                      SourcesCard(),
                      Gap(16),
                      UserOptions(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
