// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_media_dao.dart';

// ignore_for_file: type=lint
mixin _$NoteMediaDaoMixin on DatabaseAccessor<AppDatabase> {
  $FoldersTableTable get foldersTable => attachedDatabase.foldersTable;
  $NotesTableTable get notesTable => attachedDatabase.notesTable;
  $NoteMediaTableTable get noteMediaTable => attachedDatabase.noteMediaTable;
  NoteMediaDaoManager get managers => NoteMediaDaoManager(this);
}

class NoteMediaDaoManager {
  final _$NoteMediaDaoMixin _db;
  NoteMediaDaoManager(this._db);
  $$FoldersTableTableTableManager get foldersTable =>
      $$FoldersTableTableTableManager(_db.attachedDatabase, _db.foldersTable);
  $$NotesTableTableTableManager get notesTable =>
      $$NotesTableTableTableManager(_db.attachedDatabase, _db.notesTable);
  $$NoteMediaTableTableTableManager get noteMediaTable =>
      $$NoteMediaTableTableTableManager(
        _db.attachedDatabase,
        _db.noteMediaTable,
      );
}
