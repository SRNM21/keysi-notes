import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';

class UpdateNote {
  final NoteRepository repository;

  UpdateNote(this.repository);

  Future<void> call(Note note) => repository.updateNote(note);
}
