import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';

class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String folders = '/folders';
  static const String vault = '/vault';
  static const String calendar = '/calendar';
  static const String settings = '/settings';
  static const String settingsAboutRelative = 'about';
  static const String settingsAbout = '/settings/about';
  static const String calendarReminderNewRelative = 'reminder/new';
  static const String calendarReminderNew = '/calendar/reminder/new';
  static const String noteNewPattern = '/:type/new';
  static const String noteEditPattern = '/:type/edit/:id';

  static const String folderQueryParam = 'folder';
  static const String dateQueryParam = 'date';
  static const String typePathParam = 'type';
  static const String idPathParam = 'id';

  static String homeWithFolder(String? folderId) {
    if (folderId == null || folderId == AppStrings.allFolderId) {
      return home;
    }

    return '$home?$folderQueryParam=${Uri.encodeComponent(folderId)}';
  }

  static String newNote(NoteType type) => '/${type.name}/new';

  static String editNote(NoteType type, String id) => '/${type.name}/edit/$id';

  static String newCalendarReminder(DateTime date) {
    final String formatted = GDateFormat.isoDate(date);
    return '$calendarReminderNew?$dateQueryParam=$formatted';
  }
}
