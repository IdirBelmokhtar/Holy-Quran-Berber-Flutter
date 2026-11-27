part of '../surah_audio.dart';

class LastListen extends StatelessWidget {
  LastListen({super.key});

  final surahAudioCtrl = AudioCtrl.instance;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      label: 'lastListen'.tr,
      child: GestureDetector(
        onTap: () {
          surahAudioCtrl.state.isPlayingSurahsMode = true;
          surahAudioCtrl.enableSurahAutoNextListener();
          surahAudioCtrl.enableSurahPositionSaving();
          surahAudioCtrl.loadLastSurahAndPosition();
          surahAudioCtrl.state.audioPlayer.play();
          surahAudioCtrl.state.isSheetOpen.value = true;
          // surahAudioCtrl.state.boxController.openBox();
          surahAudioCtrl.jumpToSurah(
            (surahAudioCtrl.state.selectedSurahIndex.value),
          );
        },
        child: Container(
          width: 280.0,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .2),
              width: 1,
            ),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6.0),
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: <Widget>[
              // "Last listened" label
              Flexible(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'lastListen'.tr.replaceAll(' ', '\n'),
                    style: TextStyle(
                      fontFamily: 'kufi',
                      fontSize: 13,
                      height: 1.2,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Surah name, as large as the bar allows
              Expanded(
                flex: 6,
                child: Obx(
                  () => SurahNameText(
                    number: surahAudioCtrl.state.selectedSurahIndex.value + 1,
                    height: 34,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Last position
              if (context.mounted)
                Flexible(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: GetX<AudioCtrl>(
                      builder: (surahAudioController) => Text(
                        surahAudioCtrl.formatDuration(
                          Duration(
                            seconds: surahAudioCtrl.state.lastPosition.value,
                          ),
                        ),
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 15,
                          color: Theme.of(context).colorScheme.surface,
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
