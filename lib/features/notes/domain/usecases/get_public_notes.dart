import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';

class GetPublicNotes {
  final NoteRepository repository;

  GetPublicNotes(this.repository);

  Future<List<Note>> call() => repository.getPublicNotes();
}
