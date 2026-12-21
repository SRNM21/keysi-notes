import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/tables/folder_model.dart';

part 'folder_dao.g.dart';

@DriftAccessor(tables: <Type>[FoldersTable])
class FolderDao extends DatabaseAccessor<AppDatabase> with _$FolderDaoMixin {
  FolderDao(super.db);

  Future<List<FolderModel>> getAllFolders() => select(foldersTable).get();

  Future<FolderModel?> getFolderById(String id) => (select(
    foldersTable,
  )..where(($FoldersTableTable t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertFolder(FoldersTableCompanion folder) =>
      into(foldersTable).insert(folder);

  Future<bool> updateFolder(FoldersTableCompanion folder) =>
      update(foldersTable).replace(folder);

  Future<int> deleteFoldersByIds(List<String> ids) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (delete(
      foldersTable,
    )..where(($FoldersTableTable t) => t.id.isIn(ids))).go();
  }

  Future<int> pinFolders(List<String> ids, bool isPinned) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (update(foldersTable)
          ..where(($FoldersTableTable t) => t.id.isIn(ids)))
        .write(FoldersTableCompanion(isPinned: Value<bool>(isPinned)));
  }
}
