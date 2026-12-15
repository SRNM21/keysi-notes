import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/calendar_reminder_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/calendar_reminder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/settings/services/app_time_zone_service.dart';
import 'package:keysi_notes/features/settings/services/backup_crypto_service.dart';
import 'package:keysi_notes/features/settings/services/local_backup_service.dart';

class _InMemoryBackupFileGateway implements BackupFileGateway {
  String? savedFileName;
  Uint8List? savedBytes;
  bool cancelNextSave = false;
  PickedBackupFile? nextPickedFile;

  @override
  Future<String?> saveBackupFile({
    required String fileName,
    required Uint8List bytes,
    required String dialogTitle,
    required String mimeType,
  }) async {
    if (cancelNextSave) {
      return null;
    }

    savedFileName = fileName;
    savedBytes = bytes;
    return 'memory://$fileName';
  }

  @override
  Future<PickedBackupFile?> pickBackupFile({
    required String dialogTitle,
  }) async {
    return nextPickedFile;
  }
}

class _FakeNotificationService implements ReminderNotificationService {
  final List<String> cancelledIds = <String>[];
  List<CalendarReminder> lastSynced = <CalendarReminder>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> scheduleReminder(CalendarReminder reminder) async {}

  @override
  Future<void> cancelReminder(String reminderId) async {
    cancelledIds.add(reminderId);
  }

  @override
  Future<void> syncReminders(List<CalendarReminder> reminders) async {
    lastSynced = List<CalendarReminder>.from(reminders);
  }
}

void main() {
  group('LocalBackupService', () {
    late AppDatabase db;
    late AppSettingRepository appSettingRepository;
    late NoteRepository noteRepository;
    late FolderRepository folderRepository;
    late CalendarReminderRepository calendarReminderRepository;
    late AppTimeZoneService timeZoneService;
    late _FakeNotificationService notificationService;
    late _InMemoryBackupFileGateway fileGateway;
    late LocalBackupService backupService;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final NoteDao noteDao = NoteDao(db);
      final FolderDao folderDao = FolderDao(db);
      final AppSettingsDao settingsDao = AppSettingsDao(db);
      final CalendarReminderDao reminderDao = CalendarReminderDao(db);
      final PinHasher pinHasher = PinHasher();

      appSettingRepository = AppSettingRepositoryImpl(settingsDao, pinHasher);
      noteRepository = NoteRepositoryImpl(noteDao);
      folderRepository = FolderRepositoryImpl(folderDao, noteDao);
      calendarReminderRepository = CalendarReminderRepositoryImpl(reminderDao);
      timeZoneService = AppTimeZoneService(
        deviceTimeZoneResolver: () async => 'UTC',
      );
      await timeZoneService.initialize();
      notificationService = _FakeNotificationService();
      fileGateway = _InMemoryBackupFileGateway();

      backupService = LocalBackupService(
        database: db,
        appSettingRepository: appSettingRepository,
        calendarReminderRepository: calendarReminderRepository,
        reminderNotificationService: notificationService,
        timeZoneService: timeZoneService,
        fileGateway: fileGateway,
        cryptoService: BackupCryptoService(
          pinHasher: pinHasher,
          iterations: SecurityConfig.pbkdf2MinIterations,
        ),
        pinHasher: pinHasher,
        clock: () => DateTime(2026, 12, 14, 9, 30, 15),
      );

      await appSettingRepository.setPin('1234');
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'exports encrypted backup and restores replacing all current data atomically',
      () async {
        final String folderId = await folderRepository.addFolder('Personal');
        final String publicNoteId = await noteRepository.addNote(
          'Grocery List',
          'Milk and Eggs',
          NoteType.text,
          folderId: folderId,
        );
        final String privateNoteId = await noteRepository.addNote(
          'Secret Diary',
          'Top secret text',
          NoteType.text,
          folderId: folderId,
        );
        await noteRepository.hideNotes(<String>[privateNoteId]);

        final CalendarReminder originalReminder = CalendarReminder(
          id: 'rem-original',
          title: 'Dentist Visit',
          startDateTime: DateTime(2026, 12, 20, 10),
          endDateTime: DateTime(2026, 12, 20, 11),
          repeat: ReminderRepeat.weekly,
          alert: const ReminderAlert(
            value: 15,
            unit: ReminderAlertUnit.minutes,
            isCustom: true,
          ),
        );
        await calendarReminderRepository.addReminder(originalReminder);
        await appSettingRepository.setTimeZone('Asia/Tokyo');
        await appSettingRepository.setThemeMode(AppThemeMode.dark);

        final BackupExportResult? exportResult = await backupService
            .createAndSaveBackup(pin: '1234');

        expect(exportResult, isNotNull);
        expect(
          exportResult!.fileName,
          equals('keysi_notes_backup_20261214_093015.ksbackup'),
        );
        expect(exportResult.noteCount, equals(2));
        expect(exportResult.folderCount, equals(1));
        expect(exportResult.reminderCount, equals(1));
        expect(fileGateway.savedBytes, isNotNull);

        await noteRepository.deleteNotes(<String>[publicNoteId, privateNoteId]);
        await folderRepository.deleteFolders(<String>[
          folderId,
        ], deleteNotes: true);
        await calendarReminderRepository.deleteReminder('rem-original');

        final String tempFolderId = await folderRepository.addFolder('Temp');
        await noteRepository.addNote(
          'Temporary Note',
          'Should be replaced',
          NoteType.text,
          folderId: tempFolderId,
        );
        await calendarReminderRepository.addReminder(
          CalendarReminder(
            id: 'rem-temp',
            title: 'Temporary Reminder',
            startDateTime: DateTime(2026, 12, 25, 14),
            endDateTime: DateTime(2026, 12, 25, 15),
          ),
        );
        await appSettingRepository.setPin('5678');
        await appSettingRepository.setTimeZone('America/New_York');
        await appSettingRepository.setThemeMode(AppThemeMode.light);

        fileGateway.nextPickedFile = PickedBackupFile(
          fileName: fileGateway.savedFileName!,
          bytes: fileGateway.savedBytes!,
        );

        final PickedBackupFile? picked = await backupService
            .pickAndValidateBackup();
        expect(picked, isNotNull);

        final BackupRestoreSummary summary = await backupService.restoreBackup(
          bytes: picked!.bytes,
          pin: '1234',
        );

        expect(summary.noteCount, equals(2));
        expect(summary.folderCount, equals(1));
        expect(summary.reminderCount, equals(1));

        final List<Folder> restoredFolders = await folderRepository
            .getFolders();
        expect(restoredFolders.map((Folder f) => f.name), <String>['Personal']);

        final List<Note> restoredPublicNotes = await noteRepository
            .getPublicNotes();
        expect(restoredPublicNotes.map((Note n) => n.title), <String>[
          'Grocery List',
        ]);

        final List<Note> restoredPrivateNotes = await noteRepository
            .getPrivateNotes();
        expect(restoredPrivateNotes.map((Note n) => n.title), <String>[
          'Secret Diary',
        ]);

        final List<CalendarReminder> restoredReminders =
            await calendarReminderRepository.getReminders();
        expect(restoredReminders.map((CalendarReminder r) => r.id), <String>[
          'rem-original',
        ]);

        expect(await appSettingRepository.getTimeZone(), equals('Asia/Tokyo'));
        expect(timeZoneService.activeTimeZone, equals('Asia/Tokyo'));
        expect(
          await appSettingRepository.getThemeMode(),
          equals(AppThemeMode.dark),
        );
        expect(await appSettingRepository.verifyPin('1234'), isTrue);
        expect(await appSettingRepository.verifyPin('5678'), isFalse);
        expect(notificationService.cancelledIds, contains('rem-temp'));
        expect(
          notificationService.lastSynced.map((CalendarReminder r) => r.id),
          <String>['rem-original'],
        );
      },
    );

    test('returns null when user cancels backup file save', () async {
      fileGateway.cancelNextSave = true;

      final BackupExportResult? result = await backupService
          .createAndSaveBackup(pin: '1234');
      expect(result, isNull);
    });

    test(
      'failed restore with wrong PIN leaves existing database intact',
      () async {
        await noteRepository.addNote('Original', 'Keep me', NoteType.text);

        await backupService.createAndSaveBackup(pin: '1234');
        final Uint8List backupBytes = fileGateway.savedBytes!;

        await noteRepository.addNote('Current', 'Still here', NoteType.text);

        await expectLater(
          () => backupService.restoreBackup(bytes: backupBytes, pin: '9999'),
          throwsA(isA<BackupInvalidPinException>()),
        );

        final List<Note> notes = await noteRepository.getPublicNotes();
        expect(notes, hasLength(2));
      },
    );
  });
}
