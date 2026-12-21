import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';

class NoteUtils {
  const NoteUtils._();

  static List<Note> sort(List<Note> notes) {
    final List<Note> sorted = List<Note>.from(notes);

    sorted.sort((Note a, Note b) {
      if (a.isPinned != b.isPinned) {
        return b.isPinned ? 1 : -1;
      }

      return b.updatedAt.compareTo(a.updatedAt);
    });

    return sorted;
  }

  static String searchableContent(Note note) {
    return NoteDocumentCodec.extractPlainText(note.content);
  }

  static List<Note> filter({
    required List<Note> notes,
    required String? folderId,
    required String query,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();
    if (folderId == null && normalizedQuery.isEmpty) {
      return List<Note>.of(notes, growable: false);
    }

    return notes
        .where((Note note) {
          if (folderId != null && note.folderId != folderId) {
            return false;
          }

          if (normalizedQuery.isEmpty) {
            return true;
          }

          return note.title.toLowerCase().contains(normalizedQuery) ||
              searchableContent(note).toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  static int countMatches({required Note note, required String query}) {
    if (query.isEmpty) {
      return 0;
    }

    final String normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return 0;
    }

    int count = _countInText(note.title, normalizedQuery);
    if (note.content.isNotEmpty) {
      count += _countInText(searchableContent(note), normalizedQuery);
    }
    return count;
  }

  static int _countInText(String source, String normalizedQuery) {
    if (source.isEmpty) {
      return 0;
    }

    final String lower = source.toLowerCase();
    int count = 0;
    int start = 0;

    while (true) {
      final int index = lower.indexOf(normalizedQuery, start);
      if (index == -1) {
        return count;
      }

      count++;
      start = index + normalizedQuery.length;
    }
  }

  static String editRoute(Note note) => AppRoutes.editNote(note.id);
}
