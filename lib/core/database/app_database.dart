import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/calendar_reminder_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/daos/note_media_dao.dart';
import 'package:keysi_notes/core/database/tables/app_setting_model.dart';
import 'package:keysi_notes/core/database/tables/calendar_reminder_model.dart';
import 'package:keysi_notes/core/database/tables/folder_model.dart';
import 'package:keysi_notes/core/database/tables/note_media_model.dart';
import 'package:keysi_notes/core/database/tables/note_model.dart';
import 'package:keysi_notes/core/security/database_key_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    NotesTable,
    FoldersTable,
    AppSettingsTable,
    CalendarRemindersTable,
    NoteMediaTable,
  ],
  daos: <Type>[
    NoteDao,
    FolderDao,
    AppSettingsDao,
    CalendarReminderDao,
    NoteMediaDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({DatabaseKeyService? keyService})
    : super(_openConnection(keyService ?? DatabaseKeyService()));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => SecurityConfig.databaseSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(calendarRemindersTable);
      }
      if (from < 3) {
        await m.createIndex(idxNotesPrivateFolder);
        await m.createIndex(idxCalendarRemindersStart);
      }
      if (from < 4) {
        await m.createTable(noteMediaTable);
        await m.createIndex(idxNoteMediaNoteId);
      }
      if (from < 5) {
        await customStatement(SecurityConfig.dropNotesTypeColumnSql);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement(SecurityConfig.sqliteForeignKeysPragma);
    },
  );
}

LazyDatabase _openConnection(DatabaseKeyService keyService) {
  return LazyDatabase(() async {
    final Directory dbFolder = await getApplicationDocumentsDirectory();
    final File file = File(
      p.join(dbFolder.path, SecurityConfig.databaseFileName),
    );
    final String keyHex = await keyService.getOrCreateKeyHex();

    return NativeDatabase.createInBackground(
      file,
      setup: (Database rawDb) {
        if (rawDb.select(SecurityConfig.sqliteCipherPragma).isEmpty) {
          throw StateError(SecurityConfig.sqliteEncryptionUnavailableError);
        }

        rawDb.execute(SecurityConfig.hexKeyPragma(keyHex));
        rawDb.select(SecurityConfig.sqliteMasterCountQuery);
      },
    );
  });
}
