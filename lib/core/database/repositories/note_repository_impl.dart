import 'package:drift/drift.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:uuid/uuid.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteDao notesDao;
  final NoteMediaRepository? mediaRepository;

  NoteRepositoryImpl(this.notesDao, {this.mediaRepository});

  @override
  Future<List<Note>> getPublicNotes() async {
    final List<NoteModel> rows = await notesDao.getPublicNotes();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<List<Note>> getPrivateNotes() async {
    final List<NoteModel> rows = await notesDao.getPrivateNotes();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<Note?> getNoteById(String id) async {
    final NoteModel? model = await notesDao.getNoteById(id);
    return model == null ? null : _toDomain(model);
  }

  @override
  Future<String> addNote(
    String title,
    String content, {
    String? folderId,
  }) async {
    final String uuid = const Uuid().v4();
    final DateTime now = DateTime.now();

    await notesDao.insertNote(
      NotesTableCompanion(
        id: Value<String>(uuid),
        folderId: Value<String?>(folderId),
        title: Value<String>(title),
        content: Value<String>(content),
        isPinned: const Value<bool>(false),
        isPrivate: const Value<bool>(false),
        createdAt: Value<DateTime>(now),
        updatedAt: Value<DateTime>(now),
      ),
    );

    return uuid;
  }

  @override
  Future<void> deleteNotes(List<String> ids) async {
    if (ids.isEmpty) return;
    await mediaRepository?.deleteMediaForNotes(ids);
    await notesDao.deleteNotesByIds(ids);
  }

  @override
  Future<void> updateNote(Note note) async {
    await notesDao.updateNote(
      NotesTableCompanion(
        id: Value<String>(note.id),
        folderId: Value<String?>(note.folderId),
        title: Value<String>(note.title),
        content: Value<String>(note.content),
        isPinned: Value<bool>(note.isPinned),
        isPrivate: Value<bool>(note.isPrivate),
        createdAt: Value<DateTime>(note.createdAt),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  @override
  Future<int> countPublicNotes() => notesDao.getPublicNoteCount();

  @override
  Future<void> moveNotesToFolder({
    required List<String> noteIds,
    required String? folderId,
  }) => notesDao.moveNotesToFolder(noteIds: noteIds, folderId: folderId);

  @override
  Future<void> hideNotes(List<String> ids) => notesDao.hideNotes(ids);

  @override
  Future<void> unhideNotes(List<String> ids) => notesDao.unhideNotes(ids);

  @override
  Future<void> pinNotes(List<String> ids, bool isPinned) async {
    if (ids.isEmpty) return;
    await notesDao.pinNotes(ids, isPinned);
  }

  Note _toDomain(NoteModel row) {
    return Note(
      id: row.id,
      folderId: row.folderId,
      title: row.title,
      content: row.content,
      isPinned: row.isPinned,
      isPrivate: row.isPrivate,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
