import 'package:drift/drift.dart';

@DataClassName('AppSettingModel')
class AppSettingsTable extends Table {
  TextColumn get key => text()();

  TextColumn get value => text().withDefault(const Constant<String>(''))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}
