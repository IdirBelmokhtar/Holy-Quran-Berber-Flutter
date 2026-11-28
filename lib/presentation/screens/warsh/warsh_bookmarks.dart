import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// A saved Warsh ayah (Warsh numbering, separate from the Hafs bookmarks).
class WarshBookmark {
  const WarshBookmark({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.savedAt,
  });

  final int surah;
  final int ayah;
  final int page;
  final DateTime savedAt;

  String get key => '$surah:$ayah';

  Map<String, dynamic> toJson() => {
    's': surah,
    'a': ayah,
    'p': page,
    't': savedAt.millisecondsSinceEpoch,
  };

  factory WarshBookmark.fromJson(Map<String, dynamic> j) => WarshBookmark(
    surah: j['s'] as int,
    ayah: j['a'] as int,
    page: j['p'] as int,
    savedAt: DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
  );
}

/// Warsh ayah bookmarks, stored on the device.
class WarshBookmarks extends GetxController {
  static WarshBookmarks get instance =>
      GetInstance().putOrFind(() => WarshBookmarks());

  static const _key = 'WARSH_BOOKMARKS';
  final _box = GetStorage();

  /// Newest first.
  final RxList<WarshBookmark> items = <WarshBookmark>[].obs;

  @override
  void onInit() {
    final raw = _box.read<List>(_key) ?? const [];
    items.assignAll([
      for (final e in raw)
        WarshBookmark.fromJson(Map<String, dynamic>.from(e as Map)),
    ]);
    super.onInit();
  }

  bool isSaved(int surah, int ayah) =>
      items.any((b) => b.surah == surah && b.ayah == ayah);

  /// Adds or removes the bookmark; returns true when it is now saved.
  bool toggle({required int surah, required int ayah, required int page}) {
    final index = items.indexWhere((b) => b.surah == surah && b.ayah == ayah);
    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.insert(
        0,
        WarshBookmark(
          surah: surah,
          ayah: ayah,
          page: page,
          savedAt: DateTime.now(),
        ),
      );
    }
    _save();
    return index < 0;
  }

  void remove(WarshBookmark bookmark) {
    items.removeWhere((b) => b.key == bookmark.key);
    _save();
  }

  void _save() => _box.write(_key, [for (final b in items) b.toJson()]);
}
