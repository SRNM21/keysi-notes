import 'package:drift/drift.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:uuid/uuid.dart';

class FolderRepositoryImpl implements FolderRepository {
  final FolderDao dao;
  final NoteDao noteDao;

  FolderRepositoryImpl(this.dao, this.noteDao);

  @override
  Future<String> addFolder(String name) async {
    final String uuid = const Uuid().v4();
    final DateTime now = DateTime.now();

    await dao.insertFolder(
      FoldersTableCompanion(
        id: Value<String>(uuid),
        name: Value<String>(name),
        createdAt: Value<DateTime>(now),
        updatedAt: Value<DateTime>(now),
      ),
    );

    return uuid;
  }

  @override
  Future<void> deleteFolders(
    List<String> ids, {
    required bool deleteNotes,
  }) async {
    if (ids.isEmpty) return;

    await dao.attachedDatabase.transaction(() async {
      if (deleteNotes) {
        await noteDao.deleteNotesByFolderIds(ids);
      }

      await dao.deleteFoldersByIds(ids);
    });
  }

  @override
  Future<Folder?> getFolderById(String id) async {
    try {
      final (FolderModel model, int noteCount) = await (
        dao.getFolderById(id),
        noteDao.getNoteCountByFolderId(id),
      ).wait;

      return _toDomain(model, noteCount);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Folder>> getFolders() async {
    final (List<FolderModel> models, Map<String, int> noteCounts) = await (
      dao.getAllFolders(),
      noteDao.getNoteCountsByFolder(),
    ).wait;

    return models
        .map((FolderModel model) => _toDomain(model, noteCounts[model.id] ?? 0))
        .toList();
  }

  @override
  Future<void> pinFolders(List<String> ids, bool isPinned) async {
    if (ids.isEmpty) return;

    await dao.pinFolders(ids, isPinned);
  }

  @override
  Future<void> updateFolder(Folder folder) async {
    await dao.updateFolder(
      FoldersTableCompanion(
        id: Value<String>(folder.id),
        name: Value<String>(folder.name),
        isPinned: Value<bool>(folder.isPinned),
        createdAt: Value<DateTime>(folder.createdAt),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Folder _toDomain(FolderModel model, int noteCount) {
    return Folder(
      id: model.id,
      name: model.name,
      isPinned: model.isPinned,
      noteCount: noteCount,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }
}
