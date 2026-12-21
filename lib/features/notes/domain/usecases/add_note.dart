import 'package:keysi_notes/core/contracts/note_repository.dart';

class AddNote {
  final NoteRepository repository;

  AddNote(this.repository);

  Future<String> call(String title, String content, {String? folderId}) =>
      repository.addNote(title, content, folderId: folderId);
}
