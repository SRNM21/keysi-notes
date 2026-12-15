import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';

abstract interface class ReminderNotificationService {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<void> scheduleReminder(CalendarReminder reminder);
  Future<void> cancelReminder(String reminderId);
  Future<void> syncReminders(List<CalendarReminder> reminders);
}
