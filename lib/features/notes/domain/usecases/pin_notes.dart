import 'package:keysi_notes/core/contracts/note_repository.dart';

class PinNotes {
  final NoteRepository repository;

  PinNotes(this.repository);

  Future<void> call(List<String> ids, bool isPinned) =>
      repository.pinNotes(ids, isPinned);
}
