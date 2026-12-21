import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/app/app_dependencies.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/daos/note_media_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/database/seeder/database_seeder.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('DatabaseSeeder Secure PIN Initialization', () {
    late AppDatabase db;
    late AppSettingsDao appSettingDao;
    late AppSettingRepository appSettingRepository;
    late DatabaseSeeder seeder;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      appSettingDao = AppSettingsDao(db);
      appSettingRepository = AppSettingRepositoryImpl(
        appSettingDao,
        PinHasher(),
      );
      seeder = DatabaseSeeder(appSettingRepository: appSettingRepository);
    });

    tearDown(() async {
      await db.close();
    });

    test('initializes default PIN hash when no PIN configured', () async {
      expect(await appSettingRepository.hasPin(), isFalse);

      await seeder.seed();

      expect(await appSettingRepository.hasPin(), isTrue);

      final String? storedValue = await appSettingDao.getValue(
        SecurityConfig.pinStorageKey,
      );
      expect(storedValue, isNotNull);
      expect(storedValue, isNot(SecurityConfig.defaultPin));
      expect(
        storedValue,
        startsWith(
          '${SecurityConfig.pbkdf2AlgorithmId}'
          '${SecurityConfig.hashPartDelimiter}'
          '${SecurityConfig.pbkdf2Iterations}'
          '${SecurityConfig.hashPartDelimiter}',
        ),
      );

      final Stopwatch stopwatch = Stopwatch()..start();
      final bool isValid = await appSettingRepository.verifyPin(
        SecurityConfig.defaultPin,
      );
      stopwatch.stop();
      expect(isValid, isTrue);
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));

      final bool isInvalid = await appSettingRepository.verifyPin('9999');
      expect(isInvalid, isFalse);
    });

    test(
      'starts clean with zero demo folders, notes, and calendar reminders',
      () async {
        await seeder.seed();

        final int folderCount = await db.foldersTable.count().getSingle();
        final int noteCount = await db.notesTable.count().getSingle();
        final int reminderCount = await db.calendarRemindersTable
            .count()
            .getSingle();

        expect(folderCount, equals(0));
        expect(noteCount, equals(0));
        expect(reminderCount, equals(0));
      },
    );

    test(
      'repeated seeding does not overwrite an existing PIN or rehash',
      () async {
        await seeder.seed();

        final String? firstHash = await appSettingDao.getValue(
          SecurityConfig.pinStorageKey,
        );
        expect(firstHash, isNotNull);

        await seeder.seed();

        final String? secondHash = await appSettingDao.getValue(
          SecurityConfig.pinStorageKey,
        );
        expect(secondHash, equals(firstHash));
      },
    );

    test('does not overwrite user-customized PIN', () async {
      const String customPin = '4826';
      await appSettingRepository.setPin(customPin);

      final String? customHash = await appSettingDao.getValue(
        SecurityConfig.pinStorageKey,
      );
      expect(customHash, isNotNull);

      await seeder.seed();

      expect(await appSettingRepository.verifyPin(customPin), isTrue);
      expect(
        await appSettingRepository.verifyPin(SecurityConfig.defaultPin),
        isFalse,
      );

      final String? hashAfterSeed = await appSettingDao.getValue(
        SecurityConfig.pinStorageKey,
      );
      expect(hashAfterSeed, equals(customHash));
    });

    test('handles concurrent seed operations safely', () async {
      await Future.wait(<Future<void>>[
        seeder.seed(),
        seeder.seed(),
        seeder.seed(),
      ]);

      expect(await appSettingRepository.hasPin(), isTrue);
      expect(
        await appSettingRepository.verifyPin(SecurityConfig.defaultPin),
        isTrue,
      );
    });

    test(
      'PIN configuration, deletion, and reset workflow persists correctly',
      () async {
        await seeder.seed();
        expect(
          await appSettingRepository.verifyPin(SecurityConfig.defaultPin),
          isTrue,
        );

        await appSettingRepository.deletePin();
        expect(await appSettingRepository.hasPin(), isFalse);

        const String newPin = '8310';
        await appSettingRepository.setPin(newPin);
        expect(await appSettingRepository.hasPin(), isTrue);
        expect(await appSettingRepository.verifyPin(newPin), isTrue);
        expect(
          await appSettingRepository.verifyPin(SecurityConfig.defaultPin),
          isFalse,
        );
      },
    );

    test(
      'AppDependencies integrates clean production seeder and initializes PIN only',
      () async {
        final AppDependencies dependencies = AppDependencies(
          database: AppDatabase.forTesting(NativeDatabase.memory()),
        );

        try {
          expect(await dependencies.appSettingRepository.hasPin(), isFalse);

          await dependencies.seed();

          expect(await dependencies.appSettingRepository.hasPin(), isTrue);
          expect(
            await dependencies.appSettingRepository.verifyPin(
              SecurityConfig.defaultPin,
            ),
            isTrue,
          );

          final int folderCount = await dependencies.database.foldersTable
              .count()
              .getSingle();
          final int noteCount = await dependencies.database.notesTable
              .count()
              .getSingle();
          final int reminderCount = await dependencies
              .database
              .calendarRemindersTable
              .count()
              .getSingle();
          expect(folderCount, equals(0));
          expect(noteCount, equals(0));
          expect(reminderCount, equals(0));
        } finally {
          await dependencies.dispose();
        }
      },
    );

    test(
      'verifies legacy high-iteration PIN hash and upgrades it on success',
      () async {
        final PinHasher hasher = PinHasher();
        final String legacyHash = await hasher.hash(
          SecurityConfig.defaultPin,
          iterations: 200000,
        );
        await appSettingDao.setValue(
          key: SecurityConfig.pinStorageKey,
          value: legacyHash,
        );

        expect(hasher.needsRehash(legacyHash), isTrue);

        final bool isValid = await appSettingRepository.verifyPin(
          SecurityConfig.defaultPin,
        );
        expect(isValid, isTrue);

        final String? upgradedHash = await appSettingDao.getValue(
          SecurityConfig.pinStorageKey,
        );
        expect(upgradedHash, isNotNull);
        expect(upgradedHash, isNot(equals(legacyHash)));
        expect(hasher.needsRehash(upgradedHash!), isFalse);
      },
    );

    test(
      'enforces SQLite foreign keys so deleting a folder detaches surviving notes',
      () async {
        final NoteDao noteDao = NoteDao(db);
        final FolderDao folderDao = FolderDao(db);
        final NoteRepository noteRepository = NoteRepositoryImpl(noteDao);
        final FolderRepository folderRepository = FolderRepositoryImpl(
          folderDao,
          noteDao,
        );

        final String folderId = await folderRepository.addFolder('Personal');
        final String noteId = await noteRepository.addNote(
          'Kept Note',
          'Still here after folder delete',
          folderId: folderId,
        );

        await folderRepository.deleteFolders(<String>[
          folderId,
        ], deleteNotes: false);

        final Note? surviving = await noteRepository.getNoteById(noteId);
        expect(surviving, isNotNull);
        expect(surviving!.folderId, isNull);
      },
    );

    test(
      'migrates schema v4 database to v5 by dropping legacy type column while preserving notes and media',
      () async {
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'keysi_migration_v4_v5_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final File dbFile = File(p.join(tempDir.path, 'legacy_v4.sqlite'));
        final sqlite.Database rawDb = sqlite.sqlite3.open(dbFile.path);
        rawDb.execute('''
          CREATE TABLE folders_table (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL DEFAULT '',
            is_pinned INTEGER NOT NULL DEFAULT 0 CHECK (is_pinned IN (0, 1)),
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE TABLE notes_table (
            id TEXT NOT NULL PRIMARY KEY,
            folder_id TEXT NULL REFERENCES folders_table (id) ON DELETE SET NULL,
            title TEXT NOT NULL DEFAULT '',
            content TEXT NOT NULL DEFAULT '',
            type TEXT NOT NULL,
            is_pinned INTEGER NOT NULL DEFAULT 0 CHECK (is_pinned IN (0, 1)),
            is_private INTEGER NOT NULL DEFAULT 0 CHECK (is_private IN (0, 1)),
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE INDEX idx_notes_private_folder ON notes_table (is_private, folder_id);
          CREATE TABLE app_settings_table (
            "key" TEXT NOT NULL PRIMARY KEY,
            value TEXT NOT NULL DEFAULT ''
          );
          CREATE TABLE calendar_reminders_table (
            id TEXT NOT NULL PRIMARY KEY,
            title TEXT NOT NULL,
            is_all_day INTEGER NOT NULL DEFAULT 0 CHECK (is_all_day IN (0, 1)),
            start_date_time INTEGER NOT NULL,
            end_date_time INTEGER NOT NULL,
            repeat TEXT NOT NULL,
            alert_value INTEGER NOT NULL DEFAULT 0,
            alert_unit TEXT NOT NULL,
            alert_is_custom INTEGER NOT NULL DEFAULT 0 CHECK (alert_is_custom IN (0, 1)),
            is_reminder_enabled INTEGER NOT NULL DEFAULT 1 CHECK (is_reminder_enabled IN (0, 1)),
            is_completed INTEGER NOT NULL DEFAULT 0 CHECK (is_completed IN (0, 1)),
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE INDEX idx_calendar_reminders_start ON calendar_reminders_table (start_date_time);
          CREATE TABLE note_media_table (
            id TEXT NOT NULL PRIMARY KEY,
            note_id TEXT NULL REFERENCES notes_table (id) ON DELETE CASCADE,
            file_name TEXT NOT NULL,
            mime_type TEXT NOT NULL,
            width INTEGER NULL,
            height INTEGER NULL,
            byte_size INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          );
          CREATE INDEX idx_note_media_note_id ON note_media_table (note_id);
        ''');

        final int nowEpoch =
            DateTime(2026, 12, 20).millisecondsSinceEpoch ~/ 1000;
        rawDb.execute(
          'INSERT INTO notes_table (id, folder_id, title, content, type, is_pinned, is_private, created_at, updated_at) '
          "VALUES ('n1', NULL, 'Migrated Note', 'Hello v5', 'text', 1, 0, ?, ?)",
          <Object?>[nowEpoch, nowEpoch],
        );
        rawDb.execute(
          'INSERT INTO note_media_table (id, note_id, file_name, mime_type, width, height, byte_size, created_at) '
          "VALUES ('m1', 'n1', 'm1.ksmedia', 'image/png', 100, 100, 64, ?)",
          <Object?>[nowEpoch],
        );
        rawDb.execute('PRAGMA user_version = 4;');
        rawDb.close();

        final AppDatabase migratedDb = AppDatabase.forTesting(
          NativeDatabase(dbFile),
        );
        addTearDown(migratedDb.close);

        final NoteRepository migratedNoteRepo = NoteRepositoryImpl(
          NoteDao(migratedDb),
        );
        final NoteMediaDao migratedMediaDao = NoteMediaDao(migratedDb);

        final Note? migratedNote = await migratedNoteRepo.getNoteById('n1');
        expect(migratedNote, isNotNull);
        expect(migratedNote!.title, 'Migrated Note');
        expect(migratedNote.content, 'Hello v5');
        expect(migratedNote.isPinned, isTrue);

        final NoteMediaModel? migratedMedia = await migratedMediaDao
            .getMediaById('m1');
        expect(migratedMedia, isNotNull);
        expect(migratedMedia!.noteId, 'n1');

        final List<QueryRow> columns = await migratedDb
            .customSelect('PRAGMA table_info(notes_table);')
            .get();
        final List<String> columnNames = columns
            .map((QueryRow row) => row.read<String>('name'))
            .toList();
        expect(columnNames, isNot(contains('type')));
      },
    );
  });
}
