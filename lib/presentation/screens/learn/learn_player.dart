import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:quran_library/quran_library.dart';

import '../../../core/utils/constants/api_constants.dart';
import '../../controllers/riwaya_controller.dart';
import '../warsh/warsh_audio.dart';
import '../warsh/warsh_controller.dart';

/// What is played for each verse.
enum LearnMode { arabicThenKabyle, arabicOnly, kabyleOnly }

extension LearnModeInfo on LearnMode {
  String get labelKey => switch (this) {
    LearnMode.arabicThenKabyle => 'learnArabicThenKabyle',
    LearnMode.arabicOnly => 'learnArabicOnly',
    LearnMode.kabyleOnly => 'learnKabyleOnly',
  };
}

enum LearnPart { arabic, kabyle }

/// One item of the learn playlist.
class LearnStep {
  const LearnStep(this.ayah, this.part, this.url);

  /// Verse number in the riwaya numbering (0 = Basmala).
  final int ayah;
  final LearnPart part;
  final String url;
}

/// Tag put on every source, to recognise our playlist on the shared player.
class _LearnTag {
  const _LearnTag(this.session, this.index);

  final int session;
  final int index;
}

/// "Learn" playback: each verse in Arabic then its Kabyle translation
/// (or only one of them), each verse repeated N times, through the surah.
///
/// Plays on quran_library's audio player so the system media controls
/// (lock screen / notification) follow it; the library's own listeners are
/// paused while learning and re-enabled by the library when it plays again.
class LearnPlayer extends GetxController {
  static LearnPlayer get instance =>
      GetInstance().putOrFind(() => LearnPlayer());

  static const _modeKey = 'LEARN_MODE';
  static const _repeatKey = 'LEARN_REPEAT';
  static const repeatChoices = [1, 2, 3, 5];
  static const _kabyleHafsFolder = 'translate_kabyle_voix_hafs';

  final _box = GetStorage();

  final Rx<LearnMode> mode = LearnMode.arabicThenKabyle.obs;
  final RxInt repeat = 1.obs;

  /// True while our playlist is on the player.
  final RxBool active = false.obs;
  final RxBool playing = false.obs;
  final RxBool preparing = false.obs;

  /// Surah / riwaya of the current session.
  final RxInt surah = 1.obs;
  final Rx<Riwaya> riwaya = Riwaya.hafs.obs;

  /// Step currently playing (null when idle).
  final Rxn<LearnStep> current = Rxn<LearnStep>();

  List<LearnStep> _steps = const [];
  int _session = 0;
  int _consecutiveErrors = 0;
  final List<StreamSubscription> _subs = [];

  AudioPlayer get _player => AudioCtrl.instance.state.audioPlayer;

  @override
  void onInit() {
    final savedMode = _box.read<String>(_modeKey);
    mode.value = LearnMode.values.firstWhere(
      (m) => m.name == savedMode,
      orElse: () => LearnMode.arabicThenKabyle,
    );
    final savedRepeat = _box.read<int>(_repeatKey) ?? 1;
    repeat.value = repeatChoices.contains(savedRepeat) ? savedRepeat : 1;
    super.onInit();
  }

  @override
  void onClose() {
    _cancelSubs();
    super.onClose();
  }

  void setMode(LearnMode value) {
    mode.value = value;
    _box.write(_modeKey, value.name);
  }

  void setRepeat(int value) {
    repeat.value = value;
    _box.write(_repeatKey, value);
  }

  // ---------------------------------------------------------------- urls --

  static String _pad(int n) => n.toString().padLeft(3, '0');

  String _hostedFile(String folder, int surah, int ayah) =>
      '${ApiConstants.berberTranslateUrlAssets}assets/data/$folder/${_pad(surah)}/${_pad(ayah)}.mp3';

  /// Arabic recitation of a verse.
  String? _arabicUrl(Riwaya r, int surah, int ayah) {
    if (ayah == 0) return null; // Basmala: Kabyle only
    if (r == Riwaya.warsh) {
      return _hostedFile(WarshAudio.instance.reciter.value.folder, surah, ayah);
    }
    // Hafs: same reciter and URL scheme as quran_library's ayah audio.
    final reader = ReadersConstants
        .activeAyahReaders[AudioCtrl.instance.state.ayahReaderIndex.value];
    if (reader.url == ReadersConstants.ayahs1stSource) {
      final uq =
          QuranLibrary.quranCtrl.surahs[surah - 1].ayahs[ayah - 1].ayahUQNumber;
      return '${reader.url}${reader.readerNamePath}/$uq.mp3';
    }
    return '${reader.url}${reader.readerNamePath}/${_pad(surah)}${_pad(ayah)}.mp3';
  }

  /// Kabyle voice of a verse.
  String _kabyleUrl(Riwaya r, int surah, int ayah) => _hostedFile(
    r == Riwaya.warsh ? WarshAudio.kabyleVoiceFolder : _kabyleHafsFolder,
    surah,
    ayah,
  );

  String _surahName(Riwaya r, int surah) => r == Riwaya.warsh
      ? (WarshController.instance.quran?.surah(surah).nameAr ?? '')
      : QuranLibrary.quranCtrl.surahs[surah - 1].arabicName;

  // ------------------------------------------------------------- control --

  /// Builds the playlist for [verses] of [surah] starting at [fromAyah] and
  /// plays it. Returns false (and plays nothing) when the audio is not
  /// available yet.
  Future<bool> start({
    required Riwaya riwaya,
    required int surah,
    required List<int> verses,
    required int fromAyah,
  }) async {
    final steps = <LearnStep>[];
    for (final ayah in verses.where((a) => a >= fromAyah)) {
      for (int r = 0; r < repeat.value; r++) {
        if (mode.value != LearnMode.kabyleOnly) {
          final url = _arabicUrl(riwaya, surah, ayah);
          if (url != null) steps.add(LearnStep(ayah, LearnPart.arabic, url));
        }
        if (mode.value != LearnMode.arabicOnly) {
          steps.add(
            LearnStep(ayah, LearnPart.kabyle, _kabyleUrl(riwaya, surah, ayah)),
          );
        }
      }
    }
    if (steps.isEmpty) return false;

    preparing.value = true;
    // Don't start a playlist where nothing can be played (e.g. Warsh audio
    // not uploaded yet).
    if (!await _reachable(steps.first.url)) {
      preparing.value = false;
      return false;
    }

    await stop();
    WarshAudio.instance.stop();

    // Pause quran_library's own modes and listeners on the shared player
    // (page jumps, surah auto-next, last-listen position). The library
    // re-enables them itself when it plays again.
    final lib = AudioCtrl.instance.state;
    lib.isPlayingSurahsMode = false;
    lib.cancelAllSubscriptions();
    lib.isPlaying.value = false;

    final session = ++_session;
    _steps = steps;
    this.riwaya.value = riwaya;
    this.surah.value = surah;
    _consecutiveErrors = 0;

    try {
      await _player.setAudioSources([
        for (int i = 0; i < steps.length; i++)
          AudioSource.uri(Uri.parse(steps[i].url), tag: _LearnTag(session, i)),
      ], preload: true);
    } catch (_) {
      preparing.value = false;
      return false;
    }

    _listen(session);
    active.value = true;
    preparing.value = false;
    _onIndex(0);
    unawaited(_player.play());
    return true;
  }

  Future<bool> _reachable(String url) async {
    try {
      final res = await Dio().head(
        url,
        options: Options(
          followRedirects: true,
          validateStatus: (_) => true,
          receiveTimeout: const Duration(seconds: 6),
          sendTimeout: const Duration(seconds: 6),
        ),
      );
      return (res.statusCode ?? 500) < 400;
    } catch (_) {
      return false;
    }
  }

  void _listen(int session) {
    _cancelSubs();
    _subs.add(
      _player.sequenceStateStream.listen((state) {
        final tag = state.currentSource?.tag;
        if (tag is! _LearnTag || tag.session != session) {
          // Someone else (Listen screen, Hafs reader, lock screen skip) took
          // the player: our session is over.
          if (active.value) _finish();
          return;
        }
        _onIndex(tag.index);
      }),
    );
    _subs.add(
      _player.playerStateStream.listen((state) {
        if (!active.value) return;
        playing.value = state.playing;
        if (state.processingState == ProcessingState.completed) _finish();
        if (state.processingState == ProcessingState.ready) {
          _consecutiveErrors = 0;
        }
      }),
    );
    _subs.add(
      _player.playbackEventStream.listen(
        (_) {},
        onError: (Object e, StackTrace st) => _onError(),
      ),
    );
  }

  /// A file failed (e.g. a missing Kabyle recording): skip it, but give up
  /// after a few failures in a row.
  Future<void> _onError() async {
    if (!active.value) return;
    _consecutiveErrors++;
    if (_consecutiveErrors > 3 || !_player.hasNext) {
      await stop();
      return;
    }
    await _player.seekToNext();
    await _player.play();
  }

  void _onIndex(int index) {
    if (index < 0 || index >= _steps.length) return;
    final step = _steps[index];
    current.value = step;
    _publishMediaItem(step);
  }

  /// Lock-screen / notification title.
  void _publishMediaItem(LearnStep step) {
    if (!AudioCtrl.instance.state.audioServiceInitialized.value) return;
    final name = _surahName(riwaya.value, surah.value);
    final verse = step.ayah == 0 ? 'basmala'.tr : '${'ayah'.tr} ${step.ayah}';
    AudioHandler.instance.mediaItem.add(
      MediaItem(
        id: step.url,
        title: '$name · $verse',
        artist: step.part == LearnPart.kabyle
            ? 'ⵣ ${'kabyleTranslation'.tr}'
            : riwaya.value.nameKey.tr,
        album: 'appName'.tr,
      ),
    );
  }

  Future<void> togglePlay() async {
    if (!active.value) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  /// Jumps to the first step of the next / previous verse.
  Future<void> nextVerse() => _jumpVerse(1);
  Future<void> previousVerse() => _jumpVerse(-1);

  Future<void> _jumpVerse(int direction) async {
    final now = current.value;
    if (!active.value || now == null) return;
    final index = _player.currentIndex ?? 0;
    int target = -1;
    if (direction > 0) {
      for (int i = index + 1; i < _steps.length; i++) {
        if (_steps[i].ayah != now.ayah) {
          target = i;
          break;
        }
      }
    } else {
      // First step of the previous verse.
      int i = index;
      while (i > 0 && _steps[i - 1].ayah == now.ayah) {
        i--;
      }
      if (i > 0) {
        final prevAyah = _steps[i - 1].ayah;
        i--;
        while (i > 0 && _steps[i - 1].ayah == prevAyah) {
          i--;
        }
        target = i;
      }
    }
    if (target >= 0) {
      await _player.seek(Duration.zero, index: target);
      if (!_player.playing) await _player.play();
    }
  }

  Future<void> stop() async {
    if (!active.value) return;
    _finish();
    await _player.stop();
  }

  void _finish() {
    _cancelSubs();
    active.value = false;
    playing.value = false;
    current.value = null;
  }

  void _cancelSubs() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }
}
