import 'package:keysi_notes/features/notes/domain/entities/note.dart';

abstract interface class NoteRepository {
  Future<List<Note>> getPublicNotes();
  Future<List<Note>> getPrivateNotes();
  Future<Note?> getNoteById(String id);
  Future<String> addNote(
    String title,
    String content,
    NoteType type, {
    String? folderId,
  });
  Future<void> deleteNotes(List<String> ids);
  Future<void> updateNote(Note note);
  Future<int> countPublicNotes();
  Future<void> moveNotesToFolder({
    required List<String> noteIds,
    required String? folderId,
  });
  Future<void> hideNotes(List<String> ids);
  Future<void> unhideNotes(List<String> ids);
  Future<void> pinNotes(List<String> ids, bool isPinned);
}
