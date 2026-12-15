import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/app/app_dependencies.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/database/seeder/database_seeder.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';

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
      expect(storedValue, isNot(Config.defaultPin));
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
        Config.defaultPin,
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
      expect(await appSettingRepository.verifyPin(Config.defaultPin), isFalse);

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
      expect(await appSettingRepository.verifyPin(Config.defaultPin), isTrue);
    });

    test(
      'PIN configuration, deletion, and reset workflow persists correctly',
      () async {
        await seeder.seed();
        expect(await appSettingRepository.verifyPin(Config.defaultPin), isTrue);

        await appSettingRepository.deletePin();
        expect(await appSettingRepository.hasPin(), isFalse);

        const String newPin = '8310';
        await appSettingRepository.setPin(newPin);
        expect(await appSettingRepository.hasPin(), isTrue);
        expect(await appSettingRepository.verifyPin(newPin), isTrue);
        expect(
          await appSettingRepository.verifyPin(Config.defaultPin),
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
              Config.defaultPin,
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
          Config.defaultPin,
          iterations: 200000,
        );
        await appSettingDao.setValue(
          key: SecurityConfig.pinStorageKey,
          value: legacyHash,
        );

        expect(hasher.needsRehash(legacyHash), isTrue);

        final bool isValid = await appSettingRepository.verifyPin(
          Config.defaultPin,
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
          NoteType.text,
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
  });
}
