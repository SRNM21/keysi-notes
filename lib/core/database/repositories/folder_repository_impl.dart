import 'package:drift/drift.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';
import 'package:uuid/uuid.dart';

class FolderRepositoryImpl implements FolderRepository {
  final FolderDao dao;
  final NoteDao noteDao;
  final NoteMediaRepository? mediaRepository;

  FolderRepositoryImpl(this.dao, this.noteDao, {this.mediaRepository});

  @override
  Future<String> addFolder(String name) async {
    final String trimmedName = name.trim();
    final String uuid = const Uuid().v4();
    final DateTime now = DateTime.now();

    await dao.attachedDatabase.transaction(() async {
      await _assertUniqueName(trimmedName);

      await dao.insertFolder(
        FoldersTableCompanion(
          id: Value<String>(uuid),
          name: Value<String>(trimmedName),
          createdAt: Value<DateTime>(now),
          updatedAt: Value<DateTime>(now),
        ),
      );
    });

    return uuid;
  }

  @override
  Future<void> deleteFolders(
    List<String> ids, {
    required bool deleteNotes,
  }) async {
    if (ids.isEmpty) return;

    if (deleteNotes) {
      final List<String> noteIds = await noteDao.getPublicNoteIdsByFolderIds(
        ids,
      );
      await mediaRepository?.deleteMediaForNotes(noteIds);
    }

    await dao.attachedDatabase.transaction(() async {
      if (deleteNotes) {
        await noteDao.deleteNotesByFolderIds(ids);
      }

      await dao.deleteFoldersByIds(ids);
    });
  }

  @override
  Future<Folder?> getFolderById(String id) async {
    final (FolderModel? model, int noteCount) = await (
      dao.getFolderById(id),
      noteDao.getNoteCountByFolderId(id),
    ).wait;

    return model == null ? null : _toDomain(model, noteCount);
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
    final String trimmedName = folder.name.trim();

    await dao.attachedDatabase.transaction(() async {
      await _assertUniqueName(trimmedName, excludeFolderId: folder.id);

      await dao.updateFolder(
        FoldersTableCompanion(
          id: Value<String>(folder.id),
          name: Value<String>(trimmedName),
          isPinned: Value<bool>(folder.isPinned),
          createdAt: Value<DateTime>(folder.createdAt),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );
    });
  }

  Future<void> _assertUniqueName(String name, {String? excludeFolderId}) async {
    final String normalized = FolderUtils.normalizeName(name);
    if (normalized == FolderUtils.normalizeName(AppStrings.allFoldersLabel)) {
      throw const DuplicateFolderNameException();
    }

    final List<FolderModel> existing = await dao.getAllFolders();
    for (final FolderModel model in existing) {
      if (excludeFolderId != null && model.id == excludeFolderId) {
        continue;
      }
      if (FolderUtils.normalizeName(model.name) == normalized) {
        throw const DuplicateFolderNameException();
      }
    }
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
