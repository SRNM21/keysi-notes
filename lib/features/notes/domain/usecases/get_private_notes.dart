import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';

class GetPrivateNotes {
  final NoteRepository repository;

  GetPrivateNotes(this.repository);

  Future<List<Note>> call() => repository.getPrivateNotes();
}
