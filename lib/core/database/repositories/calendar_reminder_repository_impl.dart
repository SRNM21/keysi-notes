import 'package:drift/drift.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/calendar_reminder_dao.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';

class CalendarReminderRepositoryImpl implements CalendarReminderRepository {
  final CalendarReminderDao _dao;

  CalendarReminderRepositoryImpl(this._dao);

  @override
  Future<List<CalendarReminder>> getReminders() async {
    final List<CalendarReminderModel> rows = await _dao.getAllReminders();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<void> addReminder(CalendarReminder reminder) {
    final DateTime now = DateTime.now();

    return _dao.insertReminder(
      CalendarRemindersTableCompanion(
        id: Value<String>(reminder.id),
        title: Value<String>(reminder.title),
        isAllDay: Value<bool>(reminder.isAllDay),
        startDateTime: Value<DateTime>(reminder.startDateTime),
        endDateTime: Value<DateTime>(reminder.endDateTime),
        repeat: Value<String>(reminder.repeat.name),
        alertValue: Value<int>(reminder.alert.value),
        alertUnit: Value<String>(reminder.alert.unit.name),
        alertIsCustom: Value<bool>(reminder.alert.isCustom),
        isReminderEnabled: Value<bool>(reminder.isReminderEnabled),
        createdAt: Value<DateTime>(now),
        updatedAt: Value<DateTime>(now),
      ),
    );
  }

  @override
  Future<void> updateReminder(CalendarReminder reminder) {
    return _dao.updateReminder(
      id: reminder.id,
      values: CalendarRemindersTableCompanion(
        title: Value<String>(reminder.title),
        isAllDay: Value<bool>(reminder.isAllDay),
        startDateTime: Value<DateTime>(reminder.startDateTime),
        endDateTime: Value<DateTime>(reminder.endDateTime),
        repeat: Value<String>(reminder.repeat.name),
        alertValue: Value<int>(reminder.alert.value),
        alertUnit: Value<String>(reminder.alert.unit.name),
        alertIsCustom: Value<bool>(reminder.alert.isCustom),
        isReminderEnabled: Value<bool>(reminder.isReminderEnabled),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteReminder(String id) async {
    await _dao.deleteReminderById(id);
  }

  CalendarReminder _toDomain(CalendarReminderModel row) {
    return CalendarReminder(
      id: row.id,
      title: row.title,
      isAllDay: row.isAllDay,
      startDateTime: row.startDateTime,
      endDateTime: row.endDateTime,
      repeat: ReminderRepeat.values.byName(row.repeat),
      alert: ReminderAlert(
        value: row.alertValue,
        unit: ReminderAlertUnit.values.byName(row.alertUnit),
        isCustom: row.alertIsCustom,
      ),
      isReminderEnabled: row.isReminderEnabled,
    );
  }
}
