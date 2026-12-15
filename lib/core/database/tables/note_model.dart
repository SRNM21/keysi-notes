import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/tables/folder_model.dart';

@DataClassName('NoteModel')
@TableIndex(
  name: 'idx_notes_private_folder',
  columns: <Symbol>{#isPrivate, #folderId},
)
class NotesTable extends Table {
  TextColumn get id => text()();
  TextColumn get folderId => text().nullable().references(
    FoldersTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get title => text().withDefault(const Constant<String>(''))();
  TextColumn get content => text().withDefault(const Constant<String>(''))();
  TextColumn get type => text()();
  BoolColumn get isPinned =>
      boolean().withDefault(const Constant<bool>(false))();
  BoolColumn get isPrivate =>
      boolean().withDefault(const Constant<bool>(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
