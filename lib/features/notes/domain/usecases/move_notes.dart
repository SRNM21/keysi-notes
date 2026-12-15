import 'package:keysi_notes/core/contracts/note_repository.dart';

class MoveNotes {
  final NoteRepository repository;

  MoveNotes(this.repository);

  Future<void> call({
    required List<String> noteIds,
    required String? folderId,
  }) {
    return repository.moveNotesToFolder(noteIds: noteIds, folderId: folderId);
  }
}
