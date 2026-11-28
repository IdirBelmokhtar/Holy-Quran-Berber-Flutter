import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/utils/constants/api_constants.dart';
import '../learn/learn_player.dart';

/// Warsh reciters (audio hosted next to the Kabyle data, Warsh numbering).
enum WarshReciter { yassineElJazaery, ibrahimAlDossari }

extension WarshReciterInfo on WarshReciter {
  /// Folder under `assets/data/` on the hosting (same layout as the Kabyle
  /// voice: `<folder>/<SSS>/<AAA>.mp3`).
  String get folder => switch (this) {
    WarshReciter.yassineElJazaery => 'warsh_yassine_el_jazaery',
    WarshReciter.ibrahimAlDossari => 'warsh_ibrahim_al_dossari',
  };

  String get nameKey => switch (this) {
    WarshReciter.yassineElJazaery => 'readerYassineElJazaery',
    WarshReciter.ibrahimAlDossari => 'readerIbrahimAlDossari',
  };
}

/// What is currently playing, so buttons can show the right state.
enum WarshAudioKind { recitation, kabyle }

/// One player for the Warsh reader: an ayah recitation or its Kabyle voice
/// (never both at the same time).
class WarshAudio extends GetxController {
  static WarshAudio get instance => GetInstance().putOrFind(() => WarshAudio());

  static const kabyleVoiceFolder = 'translate_kabyle_voix_warsh';
  static const _reciterKey = 'WARSH_RECITER';

  final _player = AudioPlayer();
  final _box = GetStorage();

  final Rx<WarshReciter> reciter = WarshReciter.yassineElJazaery.obs;

  /// "surah:ayah:kind" of what is playing, or null.
  final RxnString playingKey = RxnString();

  @override
  void onInit() {
    final saved = _box.read<String>(_reciterKey);
    reciter.value = WarshReciter.values.firstWhere(
      (r) => r.name == saved,
      orElse: () => WarshReciter.yassineElJazaery,
    );
    super.onInit();
  }

  @override
  void onClose() {
    _player.dispose();
    super.onClose();
  }

  void setReciter(WarshReciter value) {
    reciter.value = value;
    _box.write(_reciterKey, value.name);
  }

  static String _pad(int n) => n.toString().padLeft(3, '0');

  String _url(String folder, int surah, int ayah) =>
      '${ApiConstants.berberTranslateUrlAssets}assets/data/$folder/${_pad(surah)}/${_pad(ayah)}.mp3';

  String keyOf(int surah, int ayah, WarshAudioKind kind) =>
      '$surah:$ayah:${kind.name}';

  bool isPlaying(int surah, int ayah, WarshAudioKind kind) =>
      playingKey.value == keyOf(surah, ayah, kind);

  /// Plays (or stops, if already playing) the given audio.
  /// Returns false when the file is not available.
  Future<bool> toggle(int surah, int ayah, WarshAudioKind kind) async {
    final key = keyOf(surah, ayah, kind);
    if (playingKey.value == key) {
      await stop();
      return true;
    }
    await _player.stop();
    await LearnPlayer.instance.stop(); // never two audios at once
    final folder = kind == WarshAudioKind.kabyle
        ? kabyleVoiceFolder
        : reciter.value.folder;
    try {
      await _player.setUrl(_url(folder, surah, ayah));
      playingKey.value = key;
      await _player.play();
      if (playingKey.value == key) playingKey.value = null;
      return true;
    } catch (_) {
      if (playingKey.value == key) playingKey.value = null;
      return false;
    }
  }

  /// Plays (or stops) `<folder>/<SSS>/<AAA>.mp3` from the hosting, e.g. the
  /// Hafs Kabyle voice. Returns false when the file is not available.
  Future<bool> toggleFile(String folder, int surah, int ayah) async {
    final key = '$folder:$surah:$ayah';
    if (playingKey.value == key) {
      await stop();
      return true;
    }
    await _player.stop();
    await LearnPlayer.instance.stop(); // never two audios at once
    try {
      await _player.setUrl(_url(folder, surah, ayah));
      playingKey.value = key;
      await _player.play();
      if (playingKey.value == key) playingKey.value = null;
      return true;
    } catch (_) {
      if (playingKey.value == key) playingKey.value = null;
      return false;
    }
  }

  bool isPlayingFile(String folder, int surah, int ayah) =>
      playingKey.value == '$folder:$surah:$ayah';

  Future<void> stop() async {
    playingKey.value = null;
    await _player.stop();
  }
}
