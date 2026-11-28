import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Translation: Professor Si Hadj Mohand Tayeb" - shown wherever the
/// Kabyle translation is displayed.
class TranslatorCredit extends StatelessWidget {
  const TranslatorCredit({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).hintColor;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.auto_stories_outlined,
          size: 14,
          color: ink.withValues(alpha: .6),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'translatorCredit'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'kufi',
              fontSize: 12,
              color: ink.withValues(alpha: .7),
            ),
          ),
        ),
      ],
    );
  }
}
