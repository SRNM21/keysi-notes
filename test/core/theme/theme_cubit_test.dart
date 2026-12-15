import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/app/app_dependencies.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/core/theme/theme_cubit.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/settings/services/app_time_zone_service.dart';
import 'package:keysi_notes/features/settings/views/pages/settings_page.dart';
import 'package:keysi_notes/main.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _NoOpNotificationService implements ReminderNotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> scheduleReminder(CalendarReminder reminder) async {}

  @override
  Future<void> cancelReminder(String reminderId) async {}

  @override
  Future<void> syncReminders(List<CalendarReminder> reminders) async {}
}

class _NoOpBackupFileGateway implements BackupFileGateway {
  @override
  Future<String?> saveBackupFile({
    required String fileName,
    required Uint8List bytes,
    required String dialogTitle,
    required String mimeType,
  }) async => null;

  @override
  Future<PickedBackupFile?> pickBackupFile({
    required String dialogTitle,
  }) async => null;
}

void main() {
  group('ThemeCubit & KeysiNotesApp Theme Switching', () {
    late AppDatabase db;
    late AppDependencies dependencies;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final AppTimeZoneService timeZoneService = AppTimeZoneService(
        deviceTimeZoneResolver: () async => 'Asia/Manila',
      );
      await timeZoneService.initialize();

      dependencies = AppDependencies(
        database: db,
        timeZoneService: timeZoneService,
        reminderNotificationService: _NoOpNotificationService(),
        backupFileGateway: _NoOpBackupFileGateway(),
        appInfoService: PackageAppInfoService(
          loader: () async => PackageInfo(
            appName: AppStrings.appTitle,
            packageName: 'com.greg.keysi_notes',
            version: '1.0.0',
            buildNumber: '1',
          ),
        ),
      );
      await dependencies.seed();
    });

    tearDown(() async {
      await dependencies.dispose();
    });

    test('AppThemeMode maps cleanly to Material ThemeMode and storage', () {
      expect(AppThemeMode.system.materialThemeMode, ThemeMode.system);
      expect(AppThemeMode.light.materialThemeMode, ThemeMode.light);
      expect(AppThemeMode.dark.materialThemeMode, ThemeMode.dark);
      expect(AppThemeMode.fromStorageValue('dark'), AppThemeMode.dark);
      expect(AppThemeMode.fromStorageValue('light'), AppThemeMode.light);
      expect(AppThemeMode.fromStorageValue('system'), AppThemeMode.system);
      expect(AppThemeMode.fromStorageValue('unknown'), AppThemeMode.system);
      expect(AppThemeMode.fromStorageValue(null), AppThemeMode.system);
    });

    test('ThemeCubit loads persisted theme mode and applies updates', () async {
      await dependencies.appSettingRepository.setThemeMode(AppThemeMode.dark);
      final ThemeCubit cubit = ThemeCubit(
        appSettingRepository: dependencies.appSettingRepository,
      );
      addTearDown(cubit.close);

      expect(cubit.state, AppThemeMode.system);
      await cubit.loadThemeMode();
      expect(cubit.state, AppThemeMode.dark);

      cubit.applyThemeMode(AppThemeMode.light);
      expect(cubit.state, AppThemeMode.light);
    });

    testWidgets(
      'KeysiNotesApp starts in persisted dark theme and preserves route when toggling themes',
      (WidgetTester tester) async {
        await dependencies.appSettingRepository.setThemeMode(AppThemeMode.dark);

        await tester.pumpWidget(
          KeysiNotesApp(
            dependencies: dependencies,
            initialThemeMode: AppThemeMode.dark,
          ),
        );
        await tester.pumpAndSettle();

        final BuildContext homeContext = tester.element(
          find.byType(Scaffold).first,
        );
        expect(homeContext.theme.brightness, Brightness.dark);
        expect(homeContext.colors.surface, AppColors.darkPlumSurface);

        final AnnotatedRegion<SystemUiOverlayStyle> darkRegion = tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
            );
        expect(darkRegion.value.statusBarIconBrightness, Brightness.light);

        await tester.tap(find.byTooltip(AppStrings.sidebarTooltip));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.sidebarSettingsTitle));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsPage), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsThemeLightKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SettingsPage), findsOneWidget);
        final BuildContext lightContext = tester.element(
          find.byType(SettingsPage),
        );
        expect(lightContext.theme.brightness, Brightness.light);
        expect(lightContext.colors.surface, AppColors.pastelSakura);

        final AnnotatedRegion<SystemUiOverlayStyle> lightRegion = tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
            );
        expect(lightRegion.value.statusBarIconBrightness, Brightness.dark);

        await tester.tap(
          find.byKey(const ValueKey<String>(AppStrings.settingsThemeDarkKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SettingsPage), findsOneWidget);
        expect(
          tester.element(find.byType(SettingsPage)).theme.brightness,
          Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'KeysiNotesApp dark theme renders cleanly in small phone portrait, landscape, and large text scale',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        await tester.pumpWidget(
          KeysiNotesApp(
            dependencies: dependencies,
            initialThemeMode: AppThemeMode.dark,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip(AppStrings.sidebarTooltip));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.sidebarSettingsTitle));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.physicalSize = const Size(812, 375);
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
