import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/tables/note_model.dart';

part 'note_dao.g.dart';

@DriftAccessor(tables: <Type>[NotesTable])
class NoteDao extends DatabaseAccessor<AppDatabase> with _$NoteDaoMixin {
  NoteDao(super.db);

  Future<int> getPublicNoteCount() async {
    final Expression<int> count = notesTable.id.count();

    final TypedResult result =
        await (selectOnly(notesTable)
              ..addColumns(<Expression<Object>>[count])
              ..where(notesTable.isPrivate.equals(false)))
            .getSingle();

    return result.read(count) ?? 0;
  }

  Future<List<NoteModel>> getPublicNotes() => _getNotesByPrivacy(false);

  Future<List<NoteModel>> getPrivateNotes() => _getNotesByPrivacy(true);

  Future<List<String>> getAllNoteContents() async {
    final List<TypedResult> rows = await (selectOnly(
      notesTable,
    )..addColumns(<Expression<Object>>[notesTable.content])).get();

    return rows
        .map((TypedResult row) => row.read(notesTable.content) ?? '')
        .toList();
  }

  Future<List<String>> getPublicNoteIdsByFolderIds(
    List<String> folderIds,
  ) async {
    if (folderIds.isEmpty) {
      return const <String>[];
    }

    final List<TypedResult> rows =
        await (selectOnly(notesTable)
              ..addColumns(<Expression<Object>>[notesTable.id])
              ..where(
                notesTable.folderId.isIn(folderIds) &
                    notesTable.isPrivate.equals(false),
              ))
            .get();

    return rows
        .map((TypedResult row) => row.read(notesTable.id))
        .whereType<String>()
        .toList();
  }

  Future<List<NoteModel>> _getNotesByPrivacy(bool isPrivate) {
    return (select(
      notesTable,
    )..where(($NotesTableTable t) => t.isPrivate.equals(isPrivate))).get();
  }

  Future<NoteModel?> getNoteById(String id) => (select(
    notesTable,
  )..where(($NotesTableTable t) => t.id.equals(id))).getSingleOrNull();

  Future<int> getNoteCountByFolderId(String folderId) async {
    final Expression<int> count = notesTable.id.count();

    final TypedResult result =
        await (selectOnly(notesTable)
              ..addColumns(<Expression<Object>>[count])
              ..where(
                notesTable.folderId.equals(folderId) &
                    notesTable.isPrivate.equals(false),
              ))
            .getSingle();

    return result.read(count) ?? 0;
  }

  Future<Map<String, int>> getNoteCountsByFolder() async {
    final Expression<int> count = notesTable.id.count();

    final List<TypedResult> rows =
        await (selectOnly(notesTable)
              ..addColumns(<Expression<Object>>[notesTable.folderId, count])
              ..where(notesTable.isPrivate.equals(false))
              ..groupBy(<Expression<Object>>[notesTable.folderId]))
            .get();

    final Map<String, int> counts = <String, int>{};

    for (final TypedResult row in rows) {
      final String? folderId = row.read(notesTable.folderId);
      final int noteCount = row.read(count) ?? 0;

      if (folderId != null) {
        counts[folderId] = noteCount;
      }
    }

    return counts;
  }

  Future<int> deleteNotesByFolderIds(List<String> folderIds) {
    if (folderIds.isEmpty) return Future<int>.value(0);

    return (delete(notesTable)..where(
          ($NotesTableTable t) =>
              t.folderId.isIn(folderIds) & t.isPrivate.equals(false),
        ))
        .go();
  }

  Future<void> moveNotesToFolder({
    required List<String> noteIds,
    required String? folderId,
  }) async {
    if (noteIds.isEmpty) {
      return;
    }

    await (update(
      notesTable,
    )..where(($NotesTableTable t) => t.id.isIn(noteIds))).write(
      NotesTableCompanion(
        folderId: Value<String?>(folderId),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<int> insertNote(NotesTableCompanion note) =>
      into(notesTable).insert(note);

  Future<bool> updateNote(NotesTableCompanion note) =>
      update(notesTable).replace(note);

  Future<void> hideNotes(List<String> ids) => _setNotesPrivacy(ids, true);

  Future<void> unhideNotes(List<String> ids) => _setNotesPrivacy(ids, false);

  Future<void> _setNotesPrivacy(List<String> ids, bool isPrivate) async {
    if (ids.isEmpty) {
      return;
    }

    await (update(
      notesTable,
    )..where(($NotesTableTable t) => t.id.isIn(ids))).write(
      NotesTableCompanion(
        isPrivate: Value<bool>(isPrivate),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<int> deleteNotesByIds(List<String> ids) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (delete(
      notesTable,
    )..where(($NotesTableTable t) => t.id.isIn(ids))).go();
  }

  Future<int> pinNotes(List<String> ids, bool isPinned) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (update(notesTable)..where(($NotesTableTable t) => t.id.isIn(ids)))
        .write(NotesTableCompanion(isPinned: Value<bool>(isPinned)));
  }
}
