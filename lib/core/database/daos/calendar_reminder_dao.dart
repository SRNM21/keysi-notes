import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/tables/calendar_reminder_model.dart';

part 'calendar_reminder_dao.g.dart';

@DriftAccessor(tables: <Type>[CalendarRemindersTable])
class CalendarReminderDao extends DatabaseAccessor<AppDatabase>
    with _$CalendarReminderDaoMixin {
  CalendarReminderDao(super.db);

  Future<List<CalendarReminderModel>> getAllReminders() {
    return (select(calendarRemindersTable)
          ..orderBy(<OrderingTerm Function($CalendarRemindersTableTable)>[
            ($CalendarRemindersTableTable t) =>
                OrderingTerm.asc(t.startDateTime),
          ]))
        .get();
  }

  Future<void> insertReminder(CalendarRemindersTableCompanion reminder) {
    return into(
      calendarRemindersTable,
    ).insert(reminder, mode: InsertMode.insertOrReplace);
  }

  Future<void> updateReminder({
    required String id,
    required CalendarRemindersTableCompanion values,
  }) {
    return (update(calendarRemindersTable)
          ..where(($CalendarRemindersTableTable t) => t.id.equals(id)))
        .write(values);
  }

  Future<int> deleteReminderById(String id) {
    return (delete(
      calendarRemindersTable,
    )..where(($CalendarRemindersTableTable t) => t.id.equals(id))).go();
  }
}
