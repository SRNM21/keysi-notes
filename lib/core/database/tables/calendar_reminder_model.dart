import 'package:drift/drift.dart';

@DataClassName('CalendarReminderModel')
@TableIndex(
  name: 'idx_calendar_reminders_start',
  columns: <Symbol>{#startDateTime},
)
class CalendarRemindersTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  BoolColumn get isAllDay =>
      boolean().withDefault(const Constant<bool>(false))();
  DateTimeColumn get startDateTime => dateTime()();
  DateTimeColumn get endDateTime => dateTime()();
  TextColumn get repeat => text()();
  IntColumn get alertValue => integer().withDefault(const Constant<int>(0))();
  TextColumn get alertUnit => text()();
  BoolColumn get alertIsCustom =>
      boolean().withDefault(const Constant<bool>(false))();
  BoolColumn get isReminderEnabled =>
      boolean().withDefault(const Constant<bool>(true))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant<bool>(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
