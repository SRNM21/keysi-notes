import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';

class GetNote {
  final NoteRepository repository;

  GetNote(this.repository);

  Future<Note?> call(String id) => repository.getNoteById(id);
}
