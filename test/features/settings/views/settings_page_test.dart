import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/calendar_reminder_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/calendar_reminder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/database/seeder/database_seeder.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/router/app_router.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/core/theme/theme_cubit.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';
import 'package:keysi_notes/features/settings/bloc/settings_bloc.dart';
import 'package:keysi_notes/features/settings/services/app_time_zone_service.dart';
import 'package:keysi_notes/features/settings/services/backup_crypto_service.dart';
import 'package:keysi_notes/features/settings/services/local_backup_service.dart';
import 'package:keysi_notes/features/settings/views/components/time_zone_option_tile.dart';
import 'package:keysi_notes/features/settings/views/pages/about_page.dart';
import 'package:keysi_notes/features/settings/views/pages/settings_page.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _TestBackupFileGateway implements BackupFileGateway {
  String? lastSavedFileName;
  Uint8List? lastSavedBytes;
  PickedBackupFile? nextPickedFile;
  int pickCallCount = 0;

  @override
  Future<String?> saveBackupFile({
    required String fileName,
    required Uint8List bytes,
    required String dialogTitle,
    required String mimeType,
  }) async {
    lastSavedFileName = fileName;
    lastSavedBytes = bytes;
    return 'memory://$fileName';
  }

  @override
  Future<PickedBackupFile?> pickBackupFile({
    required String dialogTitle,
  }) async {
    pickCallCount++;
    return nextPickedFile;
  }
}

class _TestNotificationService implements ReminderNotificationService {
  int syncCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> scheduleReminder(CalendarReminder reminder) async {}

  @override
  Future<void> cancelReminder(String reminderId) async {}

  @override
  Future<void> syncReminders(List<CalendarReminder> reminders) async {
    syncCount++;
  }
}

void main() {
  group('SettingsPage', () {
    late AppDatabase db;
    late AppSettingRepository appSettingRepository;
    late NoteRepository noteRepository;
    late FolderRepository folderRepository;
    late CalendarReminderRepository calendarReminderRepository;
    late AppTimeZoneService timeZoneService;
    late _TestNotificationService notificationService;
    late _TestBackupFileGateway fileGateway;
    late BackupService backupService;
    late AppInfoService appInfoService;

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
        deviceTimeZoneResolver: () async => 'Asia/Manila',
      );
      await timeZoneService.initialize();
      notificationService = _TestNotificationService();
      fileGateway = _TestBackupFileGateway();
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
        clock: () => DateTime(2026, 12, 14, 10),
      );

      appInfoService = PackageAppInfoService(
        loader: () async => PackageInfo(
          appName: AppStrings.appTitle,
          packageName: 'com.greg.keysi_notes',
          version: '1.0.0',
          buildNumber: '1',
        ),
      );

      final DatabaseSeeder seeder = DatabaseSeeder(
        appSettingRepository: appSettingRepository,
      );
      await seeder.seed();
    });

    tearDown(() async {
      await db.close();
    });

    Widget buildHarness({
      ThemeData? theme,
      GoRouter? router,
      AppThemeMode initialThemeMode = AppThemeMode.system,
    }) {
      return MultiRepositoryProvider(
        providers: <RepositoryProvider<Object>>[
          RepositoryProvider<AppSettingRepository>.value(
            value: appSettingRepository,
          ),
          RepositoryProvider<NoteRepository>.value(value: noteRepository),
          RepositoryProvider<FolderRepository>.value(value: folderRepository),
          RepositoryProvider<CalendarReminderRepository>.value(
            value: calendarReminderRepository,
          ),
          RepositoryProvider<ReminderNotificationService>.value(
            value: notificationService,
          ),
          RepositoryProvider<TimeZoneService>.value(value: timeZoneService),
          RepositoryProvider<BackupService>.value(value: backupService),
          RepositoryProvider<AppInfoService>.value(value: appInfoService),
        ],
        child: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<ThemeCubit>(
              create: (_) => ThemeCubit(
                appSettingRepository: appSettingRepository,
                initialThemeMode: initialThemeMode,
              ),
            ),
            BlocProvider<NotesBloc>(
              create: (_) => NotesBloc(
                getPublicNotes: GetPublicNotes(noteRepository),
                deleteNotes: DeleteNotes(noteRepository),
                pinNotes: PinNotes(noteRepository),
                moveNotes: MoveNotes(noteRepository),
                hideNotes: HideNotes(noteRepository),
              )..add(const LoadNotes()),
            ),
            BlocProvider<FoldersBloc>(
              create: (_) => FoldersBloc(
                getFolders: GetFolders(folderRepository),
                addFolder: AddFolder(folderRepository),
                deleteFolders: DeleteFolders(folderRepository),
                updateFolder: UpdateFolder(folderRepository),
                pinFolders: PinFolders(folderRepository),
                getNoteCount: GetNoteCount(noteRepository),
              )..add(const LoadFolders()),
            ),
          ],
          child: BlocBuilder<ThemeCubit, AppThemeMode>(
            builder: (BuildContext context, AppThemeMode themeMode) {
              return router != null
                  ? MaterialApp.router(
                      scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
                      theme: theme ?? AppTheme.lightTheme,
                      darkTheme: AppTheme.darkTheme,
                      themeMode: themeMode.materialThemeMode,
                      routerConfig: router,
                    )
                  : MaterialApp(
                      scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
                      theme: theme ?? AppTheme.lightTheme,
                      darkTheme: AppTheme.darkTheme,
                      themeMode: themeMode.materialThemeMode,
                      home: const SettingsPage(),
                    );
            },
          ),
        ),
      );
    }

    Future<void> enterPin(WidgetTester tester, String pin) async {
      for (final String digit in pin.split('')) {
        await tester.tap(find.text(digit).last);
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets(
      'renders all settings sections cleanly in light & dark mode and small phone size',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildHarness(theme: AppTheme.lightTheme));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.settingsHeaderTitle), findsOneWidget);
        expect(find.text(AppStrings.settingsThemeTitle), findsOneWidget);
        expect(find.text(AppStrings.themeSystemLabel), findsOneWidget);
        expect(find.text(AppStrings.themeLightLabel), findsOneWidget);
        expect(find.text(AppStrings.themeDarkLabel), findsOneWidget);
        expect(find.text(AppStrings.settingsTimeZoneTitle), findsOneWidget);
        expect(find.text(AppStrings.settingsVaultPinTitle), findsOneWidget);
        expect(find.text(AppStrings.settingsCreateBackupTitle), findsOneWidget);
        expect(
          find.text(AppStrings.settingsRestoreBackupTitle),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text(AppStrings.settingsAboutTitle),
          200,
        );
        expect(find.text(AppStrings.settingsAboutSectionLabel), findsOneWidget);
        expect(find.text(AppStrings.settingsAboutTitle), findsOneWidget);
        expect(find.text('Version 1.0.0'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(buildHarness(theme: AppTheme.darkTheme));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.settingsHeaderTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'theme defaults to System and live-switches between Dark, Light, and System themes',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildHarness());
        await tester.pumpAndSettle();

        expect(
          await appSettingRepository.getThemeMode(),
          equals(AppThemeMode.system),
        );
        expect(find.text(AppStrings.settingsThemeSubtitle), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsThemeDarkKey)),
        );
        await tester.pumpAndSettle();

        expect(
          await appSettingRepository.getThemeMode(),
          equals(AppThemeMode.dark),
        );

        BuildContext pageContext = tester.element(find.byType(SettingsPage));
        expect(pageContext.theme.brightness, equals(Brightness.dark));
        expect(pageContext.colors.surface, equals(AppColors.darkPlumSurface));

        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsThemeLightKey)),
        );
        await tester.pumpAndSettle();

        expect(
          await appSettingRepository.getThemeMode(),
          equals(AppThemeMode.light),
        );

        pageContext = tester.element(find.byType(SettingsPage));
        expect(pageContext.theme.brightness, equals(Brightness.light));
        expect(pageContext.colors.surface, equals(AppColors.pastelSakura));

        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsThemeSystemKey)),
        );
        await tester.pumpAndSettle();

        expect(
          await appSettingRepository.getThemeMode(),
          equals(AppThemeMode.system),
        );

        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await tester.pumpAndSettle();

        pageContext = tester.element(find.byType(SettingsPage));
        expect(pageContext.theme.brightness, equals(Brightness.dark));
      },
    );

    testWidgets(
      'editing time zone searches, persists selection, syncs reminders, and supports device default',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildHarness());
        await tester.pumpAndSettle();

        expect(find.textContaining('Asia/Manila'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsTimeZoneTileKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.selectTimeZoneTitle), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey<String>(AppStrings.timeZoneSearchFieldKey)),
          'Tokyo',
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(TimeZoneOptionTile),
            matching: find.text('Tokyo'),
          ),
        );
        await tester.pumpAndSettle();

        expect(await appSettingRepository.getTimeZone(), equals('Asia/Tokyo'));
        expect(timeZoneService.activeTimeZone, equals('Asia/Tokyo'));
        expect(notificationService.syncCount, greaterThanOrEqualTo(1));
        expect(find.textContaining('Asia/Tokyo'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsTimeZoneTileKey),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.timeZoneDeviceOptionKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(await appSettingRepository.getTimeZone(), isNull);
        expect(timeZoneService.activeTimeZone, equals('Asia/Manila'));
      },
    );

    testWidgets(
      'editing PIN verifies current PIN, validates new PIN, confirms, and updates repository',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(500, 950);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildHarness());
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsPinTileKey)),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.enterCurrentPinTitle), findsOneWidget);

        await enterPin(tester, '9999');
        await tester.pumpAndSettle();
        expect(find.textContaining('Incorrect PIN.'), findsOneWidget);

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.enterNewPinTitle), findsOneWidget);

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.pinSameAsCurrentError), findsOneWidget);

        await enterPin(tester, '2468');
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.confirmNewPinTitle), findsOneWidget);

        await enterPin(tester, '1357');
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.pinMismatchError), findsOneWidget);

        await enterPin(tester, '2468');
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.changePinSheetTitle), findsNothing);
        expect(
          await tester.runAsync(() => appSettingRepository.verifyPin('2468')),
          isTrue,
        );
        expect(
          await tester.runAsync(() => appSettingRepository.verifyPin('0000')),
          isFalse,
        );
      },
    );

    testWidgets(
      'creates PIN-encrypted backup and restores data after confirmation and backup PIN entry',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(500, 950);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await noteRepository.addNote(
          'Unique Backup Note',
          'Remember this',
          NoteType.text,
        );
        await appSettingRepository.setTimeZone('Europe/London');
        await appSettingRepository.setThemeMode(AppThemeMode.dark);

        await tester.pumpWidget(
          buildHarness(initialThemeMode: AppThemeMode.dark),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsCreateBackupTileKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.verifyPinForBackupTitle), findsOneWidget);
        await enterPin(tester, '0000');
        await tester.pumpAndSettle();

        expect(fileGateway.lastSavedBytes, isNotNull);
        expect(fileGateway.lastSavedFileName, endsWith('.ksbackup'));

        final List<Note> existingNotes = await noteRepository.getPublicNotes();
        await noteRepository.deleteNotes(
          existingNotes.map((Note n) => n.id).toList(),
        );
        await appSettingRepository.setTimeZone('Asia/Tokyo');
        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsThemeLightKey)),
        );
        await tester.pumpAndSettle();
        expect(
          tester.element(find.byType(SettingsPage)).theme.brightness,
          equals(Brightness.light),
        );
        expect(await noteRepository.getPublicNotes(), isEmpty);

        fileGateway.nextPickedFile = PickedBackupFile(
          fileName: fileGateway.lastSavedFileName!,
          bytes: fileGateway.lastSavedBytes!,
        );

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsRestoreBackupTileKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.verifyPinForRestoreTitle), findsOneWidget);
        expect(
          find.text(AppStrings.verifyPinForRestoreSubtitle),
          findsOneWidget,
        );
        expect(fileGateway.pickCallCount, equals(0));

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();

        expect(fileGateway.pickCallCount, equals(1));
        expect(find.text(AppStrings.restoreConfirmTitle), findsOneWidget);
        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.restoreConfirmButtonKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.enterBackupPinTitle), findsOneWidget);

        await enterPin(tester, '9999');
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.backupWrongPinError), findsOneWidget);

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();

        final List<Note> restoredNotes = await noteRepository.getPublicNotes();
        expect(
          restoredNotes.any((Note n) => n.title == 'Unique Backup Note'),
          isTrue,
        );
        expect(
          await appSettingRepository.getTimeZone(),
          equals('Europe/London'),
        );
        expect(
          await appSettingRepository.getThemeMode(),
          equals(AppThemeMode.dark),
        );
        expect(
          tester.element(find.byType(SettingsPage)).theme.brightness,
          equals(Brightness.dark),
        );
        expect(find.textContaining('Europe/London'), findsOneWidget);
      },
    );

    testWidgets(
      'blocks unauthorized backup restore when current PIN fails or is cancelled and requires current PIN before backup PIN',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(500, 950);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await noteRepository.addNote(
          'Old Backup Note',
          'Created under 0000',
          NoteType.text,
        );
        await tester.runAsync(
          () => backupService.createAndSaveBackup(pin: '0000'),
        );
        fileGateway.nextPickedFile = PickedBackupFile(
          fileName: fileGateway.lastSavedFileName!,
          bytes: fileGateway.lastSavedBytes!,
        );

        final List<Note> oldNotes = await noteRepository.getPublicNotes();
        await noteRepository.deleteNotes(
          oldNotes.map((Note n) => n.id).toList(),
        );
        await noteRepository.addNote(
          'Current Protected Note',
          'Must not be overwritten without PIN',
          NoteType.text,
        );
        await tester.runAsync(() => appSettingRepository.setPin('2468'));

        await tester.pumpWidget(buildHarness());
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsRestoreBackupTileKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(AppStrings.verifyPinForRestoreSubtitle),
          findsOneWidget,
        );

        await enterPin(tester, '0000');
        await tester.pumpAndSettle();
        expect(
          find.textContaining(AppStrings.invalidPinMessage),
          findsOneWidget,
        );
        expect(fileGateway.pickCallCount, equals(0));
        expect(find.text(AppStrings.restoreConfirmTitle), findsNothing);

        await tester.tap(find.byTooltip(AppStrings.closeTooltip));
        await tester.pumpAndSettle();
        expect(fileGateway.pickCallCount, equals(0));

        final List<Note> stillProtected = await noteRepository.getPublicNotes();
        expect(
          stillProtected.map((Note n) => n.title),
          equals(<String>['Current Protected Note']),
        );

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsRestoreBackupTileKey),
          ),
        );
        await tester.pumpAndSettle();

        await enterPin(tester, '2468');
        await tester.pumpAndSettle();

        expect(fileGateway.pickCallCount, equals(1));
        expect(find.text(AppStrings.restoreConfirmTitle), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.restoreConfirmButtonKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.enterBackupPinTitle), findsOneWidget);
        await enterPin(tester, '0000');
        await tester.pumpAndSettle();

        final List<Note> restoredNotes = await noteRepository.getPublicNotes();
        expect(
          restoredNotes.map((Note n) => n.title),
          equals(<String>['Old Backup Note']),
        );
      },
    );

    test(
      'SettingsBloc rejects StartRestoreBackup with invalid PIN without opening file picker',
      () async {
        final SettingsBloc bloc = SettingsBloc(
          appSettingRepository: appSettingRepository,
          timeZoneService: timeZoneService,
          backupService: backupService,
          calendarReminderRepository: calendarReminderRepository,
          reminderNotificationService: notificationService,
          appInfoService: appInfoService,
        );
        addTearDown(bloc.close);

        bloc.add(const LoadSettings());
        await bloc.stream.firstWhere((SettingsState s) => s is SettingsLoaded);

        bloc.add(const StartRestoreBackup(pin: '9999'));
        final SettingsLoaded loaded =
            await bloc.stream.firstWhere(
                  (SettingsState s) => s is SettingsLoaded && !s.isRestoring,
                )
                as SettingsLoaded;

        expect(fileGateway.pickCallCount, equals(0));
        expect(loaded.isRestoring, isFalse);
        expect(loaded.pendingRestoreFile, isNull);
        expect(loaded.feedback?.isError, isTrue);
        expect(loaded.feedback?.message, equals(AppStrings.invalidPinMessage));
      },
    );

    testWidgets('sidebar navigates to Settings route', (
      WidgetTester tester,
    ) async {
      final GoRouter router = appRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(buildHarness(router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.sidebarTooltip));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.sidebarSettingsTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.sidebarSettingsTitle));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(find.text(AppStrings.settingsThemeTitle), findsOneWidget);
    });

    testWidgets(
      'tapping About tile opens AboutPage via GoRouter and returns cleanly',
      (WidgetTester tester) async {
        final GoRouter router = appRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(buildHarness(router: router));
        await tester.pumpAndSettle();

        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();

        final Finder aboutTile = find.byKey(
          const ValueKey<String>(AppStrings.settingsAboutTileKey),
        );
        await tester.scrollUntilVisible(aboutTile, 200);
        await tester.tap(aboutTile);
        await tester.pumpAndSettle();

        expect(find.byType(AboutPage), findsOneWidget);
        expect(find.text(AppStrings.aboutHeaderTitle), findsOneWidget);
        expect(find.text(AppStrings.aboutSignOffMessage), findsOneWidget);
        expect(find.text('Version 1.0.0 (1)'), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();

        expect(find.byType(AboutPage), findsNothing);
        expect(find.byType(SettingsPage), findsOneWidget);
      },
    );
  });
}
