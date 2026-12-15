import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';

sealed class ReminderDetailResult {
  const ReminderDetailResult();
}

final class ReminderDetailUpdated extends ReminderDetailResult {
  final CalendarReminder reminder;

  const ReminderDetailUpdated(this.reminder);
}

final class ReminderDetailDeleted extends ReminderDetailResult {
  final String id;

  const ReminderDetailDeleted(this.id);
}
