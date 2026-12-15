import 'package:drift/drift.dart';

@DataClassName('FolderModel')
class FoldersTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withDefault(const Constant<String>(''))();
  BoolColumn get isPinned =>
      boolean().withDefault(const Constant<bool>(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
