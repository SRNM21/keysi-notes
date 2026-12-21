import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/usecases/add_note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/update_note.dart';

class SaveService {
  final AddNote addNote;
  final UpdateNote updateNote;
  final GetNote getNote;
  final NoteMediaRepository? noteMediaRepository;

  SaveService({
    required this.addNote,
    required this.updateNote,
    required this.getNote,
    this.noteMediaRepository,
  });

  Future<String?> saveNote({
    required String? id,
    required String title,
    required NoteDocument document,
    required bool isPinned,
    String? folderId,
  }) async {
    if (!_hasMeaningfulContent(title, document)) {
      return null;
    }

    final String encodedContent = NoteDocumentCodec.encode(document);

    if (id == null) {
      final String newId = await addNote(
        title,
        encodedContent,
        folderId: folderId,
      );
      await noteMediaRepository?.syncNoteMedia(
        noteId: newId,
        referencedMediaIds: document.referencedImageIds,
      );
      return newId;
    }

    final Note? existingNote = await getNote(id);
    final String? targetFolderId = existingNote != null
        ? existingNote.folderId
        : folderId;

    if (existingNote != null &&
        existingNote.title == title &&
        existingNote.isPinned == isPinned &&
        existingNote.folderId == targetFolderId &&
        (existingNote.content == encodedContent ||
            NoteDocumentCodec.decode(
              existingNote.content,
            ).contentEquals(document))) {
      return null;
    }

    await updateNote(
      Note(
        id: id,
        folderId: targetFolderId,
        title: title,
        content: encodedContent,
        isPinned: isPinned,
        isPrivate: existingNote?.isPrivate ?? false,
        createdAt: existingNote?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    await noteMediaRepository?.syncNoteMedia(
      noteId: id,
      referencedMediaIds: document.referencedImageIds,
    );

    return null;
  }

  bool _hasMeaningfulContent(String title, NoteDocument document) {
    return title.trim().isNotEmpty || document.hasMeaningfulContent;
  }
}
