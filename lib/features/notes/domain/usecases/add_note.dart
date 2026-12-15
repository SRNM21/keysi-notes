import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';

class AddNote {
  final NoteRepository repository;

  AddNote(this.repository);

  Future<String> call(
    String title,
    String content,
    NoteType type, {
    String? folderId,
  }) => repository.addNote(title, content, type, folderId: folderId);
}
