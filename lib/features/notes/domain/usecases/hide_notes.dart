import 'package:keysi_notes/core/contracts/note_repository.dart';

class HideNotes {
  final NoteRepository repository;

  HideNotes(this.repository);

  Future<void> call(List<String> ids) {
    return repository.hideNotes(ids);
  }
}
