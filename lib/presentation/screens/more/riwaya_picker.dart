import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/riwaya_controller.dart';

/// Two cards to choose between Warsh (recommended) and Hafs.
class RiwayaPicker extends StatelessWidget {
  const RiwayaPicker({super.key, this.onChosen});

  final ValueChanged<Riwaya>? onChosen;

  @override
  Widget build(BuildContext context) {
    final ctrl = RiwayaController.instance;
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return Obx(
      () => Column(
        children: [
          for (final r in Riwaya.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Material(
                color: ctrl.current.value == r
                    ? scheme.surface.withValues(alpha: .18)
                    : scheme.surface.withValues(alpha: .06),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                child: InkWell(
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  onTap: () {
                    ctrl.choose(r);
                    onChosen?.call(r);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      border: Border.all(
                        color: ctrl.current.value == r
                            ? scheme.surface
                            : scheme.surface.withValues(alpha: .25),
                        width: ctrl.current.value == r ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          ctrl.current.value == r
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: ink,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    r.nameKey.tr,
                                    style: TextStyle(
                                      fontFamily: 'kufi',
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: ink,
                                    ),
                                  ),
                                  if (r == Riwaya.warsh)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.primary,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(8),
                                        ),
                                      ),
                                      child: Text(
                                        'recommended'.tr,
                                        style: TextStyle(
                                          fontFamily: 'kufi',
                                          fontSize: 11,
                                          color: scheme.secondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                r.descriptionKey.tr,
                                style: TextStyle(
                                  fontFamily: 'kufi',
                                  fontSize: 13,
                                  color: ink.withValues(alpha: .75),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// First-launch question: which riwaya to read (Warsh recommended).
class RiwayaFirstChoiceSheet extends StatelessWidget {
  const RiwayaFirstChoiceSheet({super.key});

  static Future<void> showIfNeeded() async {
    if (RiwayaController.instance.hasChosen) return;
    await Get.bottomSheet(
      const RiwayaFirstChoiceSheet(),
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = Theme.of(context).hintColor;
    return PopScope(
      canPop: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'chooseRiwaya'.tr,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'chooseRiwayaHint'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 13,
                  color: ink.withValues(alpha: .7),
                ),
              ),
              const SizedBox(height: 14),
              RiwayaPicker(onChosen: (_) => Get.back()),
            ],
          ),
        ),
      ),
    );
  }
}
