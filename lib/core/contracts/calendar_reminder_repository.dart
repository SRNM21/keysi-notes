import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';

abstract interface class CalendarReminderRepository {
  Future<List<CalendarReminder>> getReminders();
  Future<void> addReminder(CalendarReminder reminder);
  Future<void> updateReminder(CalendarReminder reminder);
  Future<void> deleteReminder(String id);
}
