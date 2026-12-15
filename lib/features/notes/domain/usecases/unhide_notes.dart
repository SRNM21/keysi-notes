import 'package:keysi_notes/core/contracts/note_repository.dart';

class UnhideNotes {
  final NoteRepository repository;

  UnhideNotes(this.repository);

  Future<void> call(List<String> ids) {
    return repository.unhideNotes(ids);
  }
}
