import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/tables/note_media_model.dart';

part 'note_media_dao.g.dart';

@DriftAccessor(tables: <Type>[NoteMediaTable])
class NoteMediaDao extends DatabaseAccessor<AppDatabase>
    with _$NoteMediaDaoMixin {
  NoteMediaDao(super.db);

  Future<int> insertMedia(NoteMediaTableCompanion entry) =>
      into(noteMediaTable).insert(entry, mode: InsertMode.insertOrReplace);

  Future<NoteMediaModel?> getMediaById(String id) => (select(
    noteMediaTable,
  )..where(($NoteMediaTableTable t) => t.id.equals(id))).getSingleOrNull();

  Future<List<NoteMediaModel>> getAllMedia() => select(noteMediaTable).get();

  Future<List<NoteMediaModel>> getMediaByIds(List<String> ids) {
    if (ids.isEmpty) {
      return Future<List<NoteMediaModel>>.value(const <NoteMediaModel>[]);
    }
    return (select(
      noteMediaTable,
    )..where(($NoteMediaTableTable t) => t.id.isIn(ids))).get();
  }

  Future<List<NoteMediaModel>> getMediaByNoteIds(List<String> noteIds) {
    if (noteIds.isEmpty) {
      return Future<List<NoteMediaModel>>.value(const <NoteMediaModel>[]);
    }
    return (select(
      noteMediaTable,
    )..where(($NoteMediaTableTable t) => t.noteId.isIn(noteIds))).get();
  }

  Future<void> linkMediaToNote({
    required String noteId,
    required List<String> mediaIds,
  }) async {
    if (mediaIds.isEmpty) {
      return;
    }

    await (update(noteMediaTable)
          ..where(($NoteMediaTableTable t) => t.id.isIn(mediaIds)))
        .write(NoteMediaTableCompanion(noteId: Value<String?>(noteId)));
  }

  Future<void> unlinkMissingMediaForNote({
    required String noteId,
    required List<String> keepMediaIds,
  }) async {
    final UpdateStatement<$NoteMediaTableTable, NoteMediaModel> statement =
        update(noteMediaTable)..where(($NoteMediaTableTable t) {
          final Expression<bool> belongsToNote = t.noteId.equals(noteId);
          if (keepMediaIds.isEmpty) {
            return belongsToNote;
          }
          return belongsToNote & t.id.isNotIn(keepMediaIds);
        });

    await statement.write(
      const NoteMediaTableCompanion(noteId: Value<String?>(null)),
    );
  }

  Future<int> deleteMediaByIds(List<String> ids) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (delete(
      noteMediaTable,
    )..where(($NoteMediaTableTable t) => t.id.isIn(ids))).go();
  }

  Future<int> deleteAllMedia() => delete(noteMediaTable).go();
}
