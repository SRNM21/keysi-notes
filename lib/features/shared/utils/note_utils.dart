import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/utils/checklist_converter.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';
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
    if (note.type != NoteType.list || note.content.isEmpty) {
      return note.content;
    }

    final List<ChecklistItem> items = ChecklistConverter.decode(note.content);
    if (items.isEmpty) {
      return note.content;
    }

    return items.map((ChecklistItem item) => item.text).join(' ');
  }

  static List<Note> filter({
    required List<Note> notes,
    required String? folderId,
    required String query,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();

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
    final String normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return 0;
    }

    final String text = '${note.title} ${searchableContent(note)}'
        .toLowerCase();
    int count = 0;
    int start = 0;

    while (true) {
      final int index = text.indexOf(normalizedQuery, start);

      if (index == -1) {
        return count;
      }

      count++;
      start = index + normalizedQuery.length;
    }
  }

  static String editRoute(Note note) => AppRoutes.editNote(note.type, note.id);
}
