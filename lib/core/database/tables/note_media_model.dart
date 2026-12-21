import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/tables/note_model.dart';

@DataClassName('NoteMediaModel')
@TableIndex(name: 'idx_note_media_note_id', columns: <Symbol>{#noteId})
class NoteMediaTable extends Table {
  TextColumn get id => text()();
  TextColumn get noteId => text().nullable().references(
    NotesTable,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get fileName => text()();
  TextColumn get mimeType => text()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  IntColumn get byteSize => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
