import 'package:keysi_notes/core/config/app_strings.dart';

enum CalendarReminderStatus {
  upcoming,
  ongoing,
  completed;

  String get label => switch (this) {
    CalendarReminderStatus.upcoming => AppStrings.upcomingStatusLabel,
    CalendarReminderStatus.ongoing => AppStrings.ongoingStatusLabel,
    CalendarReminderStatus.completed => AppStrings.completedStatusLabel,
  };
}
