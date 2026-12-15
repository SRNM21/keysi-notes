import 'package:keysi_notes/core/contracts/note_repository.dart';

class DeleteNotes {
  final NoteRepository repository;

  DeleteNotes(this.repository);

  Future<void> call(List<String> ids) => repository.deleteNotes(ids);
}
