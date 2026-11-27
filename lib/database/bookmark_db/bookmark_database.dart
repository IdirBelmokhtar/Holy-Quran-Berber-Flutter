import 'package:drift/drift.dart';
import 'package:get_storage/get_storage.dart';

import '../../presentation/screens/quran_page/data/model/bookmark.dart';
import '../../presentation/screens/quran_page/data/model/bookmark_ayahs.dart';
import 'connection/connection.dart';

part 'bookmark_database.g.dart';

@DriftDatabase(tables: [Bookmarks, BookmarksAyahs])
class BookmarkDatabase extends _$BookmarkDatabase {
  BookmarkDatabase._internal() : super(openConnection('notesBookmarks.db'));

  static final BookmarkDatabase _instance = BookmarkDatabase._internal();

  factory BookmarkDatabase() => _instance;

  @override
  int get schemaVersion => 10;

  Future<bool> _shouldRunUpgrade() async {
    bool hasUpgraded = GetStorage().read('db_upgrade_9') ?? false;

    if (!hasUpgraded) {
      await GetStorage().write('db_upgrade_9', true);
      return true;
    }
    return false;
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 9) {
        final shouldRun = await _shouldRunUpgrade();
        if (shouldRun) {
          await m.renameTable(bookmarks, 'bookmarkTable');
          await m.renameTable(bookmarksAyahs, 'bookmarkTextTable');

          await m.renameColumn(bookmarks, 'sorahName', bookmarks.sorahName);
          await m.renameColumn(bookmarks, 'pageNum', bookmarks.pageNum);
          await m.renameColumn(bookmarks, 'lastRead', bookmarks.lastRead);

          await m.renameColumn(
            bookmarksAyahs,
            'sorahName',
            bookmarksAyahs.surahName,
          );
          await m.renameColumn(
            bookmarksAyahs,
            'sorahNum',
            bookmarksAyahs.surahNumber,
          );
          await m.renameColumn(
            bookmarksAyahs,
            'pageNum',
            bookmarksAyahs.pageNumber,
          );
          await m.renameColumn(
            bookmarksAyahs,
            'ayahNum',
            bookmarksAyahs.ayahNumber,
          );
          await m.renameColumn(
            bookmarksAyahs,
            'nomPageF',
            bookmarksAyahs.ayahUQNumber,
          );
          await m.renameColumn(
            bookmarksAyahs,
            'lastRead',
            bookmarksAyahs.lastRead,
          );
        }
      }
      if (from < 10) {
        // The adhkar feature was removed: drop its table (old and new names).
        await customStatement('DROP TABLE IF EXISTS adhkar');
        await customStatement('DROP TABLE IF EXISTS azkarTable');
      }
    },
  );

  /// -------[BookmarkPage]--------
  Future<int> addBookmark(BookmarksCompanion bookmark) =>
      into(bookmarks).insert(bookmark);

  Future<int> deleteBookmark(int id) =>
      (delete(bookmarks)..where((tbl) => tbl.id.equals(id))).go();

  Future<int> updateBookmark(BookmarksCompanion bookmark, int id) =>
      (update(bookmarks)..where((tbl) => tbl.id.equals(id))).write(bookmark);

  Future<List<Bookmark>> getBookmarks() => select(bookmarks).get();

  /// -------[BookmarkAyah]--------
  Future<int> addBookmarkAyah(BookmarksAyahsCompanion bookmarkAyah) =>
      into(bookmarksAyahs).insert(bookmarkAyah);

  Future<int> deleteBookmarkAyah(int id) =>
      (delete(bookmarksAyahs)..where((tbl) => tbl.id.equals(id))).go();

  Future<int> updateBookmarkAyah(
    BookmarksAyahsCompanion bookmarkAyah,
    int id,
  ) => (update(
    bookmarksAyahs,
  )..where((tbl) => tbl.id.equals(id))).write(bookmarkAyah);

  Future<List<BookmarksAyah>> getAllBookmarkAyahs() =>
      select(bookmarksAyahs).get();
}
