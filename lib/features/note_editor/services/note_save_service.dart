import 'package:keysi_notes/core/utils/checklist_converter.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/add_note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/update_note.dart';

class SaveService {
  final AddNote addNote;
  final UpdateNote updateNote;
  final GetNote getNote;

  SaveService({
    required this.addNote,
    required this.updateNote,
    required this.getNote,
  });

  Future<String?> saveNote({
    required String? id,
    required String title,
    required String content,
    required NoteType type,
    required List<ChecklistItem> checklistItems,
    required bool isPinned,
    String? folderId,
  }) async {
    if (!_hasMeaningfulContent(title, content, type, checklistItems)) {
      return null;
    }

    final String finalContent = _buildFinalContent(
      content,
      type,
      checklistItems,
    );

    if (id == null) {
      return addNote(title, finalContent, type, folderId: folderId);
    }

    final Note? existingNote = await getNote(id);
    final String? targetFolderId = existingNote != null
        ? existingNote.folderId
        : folderId;

    if (existingNote != null &&
        existingNote.title == title &&
        existingNote.content == finalContent &&
        existingNote.type == type &&
        existingNote.isPinned == isPinned &&
        existingNote.folderId == targetFolderId) {
      return null;
    }

    await updateNote(
      Note(
        id: id,
        folderId: targetFolderId,
        title: title,
        content: finalContent,
        type: type,
        isPinned: isPinned,
        isPrivate: existingNote?.isPrivate ?? false,
        createdAt: existingNote?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    return null;
  }

  bool _hasMeaningfulContent(
    String title,
    String content,
    NoteType type,
    List<ChecklistItem> checklistItems,
  ) {
    final bool isTitleEmpty = title.trim().isEmpty;
    final bool isContentEmpty = type == NoteType.list
        ? checklistItems.every((ChecklistItem item) => item.text.trim().isEmpty)
        : content.trim().isEmpty;

    return !isTitleEmpty || !isContentEmpty;
  }

  String _buildFinalContent(
    String content,
    NoteType type,
    List<ChecklistItem> checklistItems,
  ) {
    if (type == NoteType.list) {
      return ChecklistConverter.encode(checklistItems);
    }
    return content;
  }
}
