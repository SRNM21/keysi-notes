// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_reminder_dao.dart';

// ignore_for_file: type=lint
mixin _$CalendarReminderDaoMixin on DatabaseAccessor<AppDatabase> {
  $CalendarRemindersTableTable get calendarRemindersTable =>
      attachedDatabase.calendarRemindersTable;
  CalendarReminderDaoManager get managers => CalendarReminderDaoManager(this);
}

class CalendarReminderDaoManager {
  final _$CalendarReminderDaoMixin _db;
  CalendarReminderDaoManager(this._db);
  $$CalendarRemindersTableTableTableManager get calendarRemindersTable =>
      $$CalendarRemindersTableTableTableManager(
        _db.attachedDatabase,
        _db.calendarRemindersTable,
      );
}
