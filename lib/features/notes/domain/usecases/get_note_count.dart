import 'package:keysi_notes/core/contracts/note_repository.dart';

class GetNoteCount {
  final NoteRepository repository;

  GetNoteCount(this.repository);

  Future<int> call() {
    return repository.countPublicNotes();
  }
}
