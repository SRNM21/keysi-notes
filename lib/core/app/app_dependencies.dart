import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/image_picker_gateway.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/calendar_reminder_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/daos/note_media_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/calendar_reminder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_media_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/database/seeder/database_seeder.dart';
import 'package:keysi_notes/core/media/file_picker_image_picker_gateway.dart';
import 'package:keysi_notes/core/security/media_crypto_service.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/core/update/github_app_update_service.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/services/local_reminder_notification_service.dart';
import 'package:keysi_notes/features/settings/services/app_time_zone_service.dart';
import 'package:keysi_notes/features/settings/services/file_picker_backup_file_gateway.dart';
import 'package:keysi_notes/features/settings/services/local_backup_service.dart';

class AppDependencies {
  final AppDatabase database;

  late final NoteRepository noteRepository;
  late final NoteMediaRepository noteMediaRepository;
  late final ImagePickerGateway imagePickerGateway;
  late final FolderRepository folderRepository;
  late final AppSettingRepository appSettingRepository;
  late final CalendarReminderRepository calendarReminderRepository;
  late final TimeZoneService timeZoneService;
  late final ReminderNotificationService reminderNotificationService;
  late final BackupFileGateway backupFileGateway;
  late final BackupService backupService;
  late final AppInfoService appInfoService;
  late final AppUpdateService appUpdateService;
  late final DatabaseSeeder databaseSeeder;
  Future<void>? _notificationsInitFuture;

  AppDependencies({
    AppDatabase? database,
    NoteMediaRepository? noteMediaRepository,
    ImagePickerGateway? imagePickerGateway,
    TimeZoneService? timeZoneService,
    ReminderNotificationService? reminderNotificationService,
    BackupFileGateway? backupFileGateway,
    BackupService? backupService,
    AppInfoService? appInfoService,
    AppUpdateService? appUpdateService,
  }) : database = database ?? AppDatabase() {
    final NoteDao noteDao = NoteDao(this.database);
    final NoteMediaDao noteMediaDao = NoteMediaDao(this.database);
    final FolderDao folderDao = FolderDao(this.database);
    final AppSettingsDao appSettingsDao = AppSettingsDao(this.database);
    final CalendarReminderDao calendarReminderDao = CalendarReminderDao(
      this.database,
    );
    final PinHasher pinHasher = PinHasher();

    this.noteMediaRepository =
        noteMediaRepository ??
        NoteMediaRepositoryImpl(
          mediaDao: noteMediaDao,
          noteDao: noteDao,
          cryptoService: MediaCryptoService(),
        );
    this.imagePickerGateway =
        imagePickerGateway ?? const FilePickerImagePickerGateway();

    noteRepository = NoteRepositoryImpl(
      noteDao,
      mediaRepository: this.noteMediaRepository,
    );
    folderRepository = FolderRepositoryImpl(
      folderDao,
      noteDao,
      mediaRepository: this.noteMediaRepository,
    );
    calendarReminderRepository = CalendarReminderRepositoryImpl(
      calendarReminderDao,
    );
    this.timeZoneService = timeZoneService ?? AppTimeZoneService();
    this.reminderNotificationService =
        reminderNotificationService ??
        LocalReminderNotificationService(timeZoneService: this.timeZoneService);

    appSettingRepository = AppSettingRepositoryImpl(appSettingsDao, pinHasher);

    this.backupFileGateway =
        backupFileGateway ?? const FilePickerBackupFileGateway();
    this.backupService =
        backupService ??
        LocalBackupService(
          database: this.database,
          appSettingRepository: appSettingRepository,
          calendarReminderRepository: calendarReminderRepository,
          reminderNotificationService: this.reminderNotificationService,
          timeZoneService: this.timeZoneService,
          fileGateway: this.backupFileGateway,
          noteMediaRepository: this.noteMediaRepository,
          pinHasher: pinHasher,
        );

    this.appInfoService = appInfoService ?? PackageAppInfoService();
    this.appUpdateService =
        appUpdateService ??
        GitHubAppUpdateService(appInfoService: this.appInfoService);

    databaseSeeder = DatabaseSeeder(appSettingRepository: appSettingRepository);
  }

  Future<void> seed() async {
    await databaseSeeder.seed();
  }

  Future<void> cleanupOrphanedMedia() async {
    try {
      await noteMediaRepository.cleanupUnreferencedMedia();
    } catch (_) {}
  }

  Future<void> initializeNotifications() {
    return _notificationsInitFuture ??= _performNotificationInit().catchError((
      Object _,
    ) {
      _notificationsInitFuture = null;
    });
  }

  Future<void> _performNotificationInit() async {
    final String? savedTimeZone = await appSettingRepository.getTimeZone();
    await timeZoneService.initialize(savedTimeZone: savedTimeZone);
    await reminderNotificationService.initialize();
    final List<CalendarReminder> reminders = await calendarReminderRepository
        .getReminders();
    await reminderNotificationService.syncReminders(reminders);
  }

  Future<void> dispose() async {
    await database.close();
  }
}
