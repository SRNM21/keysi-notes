import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/app/app_dependencies.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/router/app_router.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/settings/services/app_time_zone_service.dart';
import 'package:keysi_notes/main.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _NoopNotificationService implements ReminderNotificationService {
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

class _FakeUiAppUpdateService implements AppUpdateService {
  AppUpdateCheckResult nextCheckResult;
  AppUpdateInstallOutcome nextInstallOutcome;
  bool canInstall;
  Completer<String>? downloadCompleter;
  void Function(AppUpdateDownloadProgress progress)? activeOnProgress;
  int checkCount = 0;
  int installCount = 0;

  _FakeUiAppUpdateService({
    required this.nextCheckResult,
    this.nextInstallOutcome = AppUpdateInstallOutcome.installerLaunched,
    this.canInstall = true,
  });

  @override
  Future<AppUpdateCheckResult> checkForUpdate({
    bool forceRefresh = false,
  }) async {
    checkCount++;
    return nextCheckResult;
  }

  @override
  Future<String> downloadUpdate(
    AppUpdateRelease release, {
    required void Function(AppUpdateDownloadProgress progress) onProgress,
  }) async {
    activeOnProgress = onProgress;
    if (downloadCompleter != null) {
      return downloadCompleter!.future;
    }
    onProgress(
      const AppUpdateDownloadProgress(
        receivedBytes: 5242880,
        totalBytes: 10485760,
      ),
    );
    return '/cache/app_updates/keysi-notes-1.2.0.apk';
  }

  @override
  Future<AppUpdateInstallOutcome> installUpdate(
    String apkFilePath, {
    required String targetVersion,
  }) async {
    installCount++;
    return nextInstallOutcome;
  }

  @override
  Future<bool> canInstallUpdates() async => canInstall;

  @override
  void cancelDownload() {
    final Completer<String>? pending = downloadCompleter;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(const AppUpdateCancelledException());
    }
  }
}

const AppUpdateRelease _releaseV120 = AppUpdateRelease(
  version: '1.2.0',
  tagName: 'v1.2.0',
  releaseName: 'Cozy Update 1.2.0',
  releaseNotes: '- Added in-app GitHub Release updates\n- Polished Settings UI',
  downloadUrl:
      'https://github.com/SRNM21/keysi-notes/releases/download/v1.2.0/app-release.apk',
  assetName: 'app-release.apk',
  assetSizeBytes: 10485760,
);

void main() {
  group('Settings In-App Update UI', () {
    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    Future<AppDependencies> createDependencies(
      _FakeUiAppUpdateService updateService,
    ) async {
      final AppTimeZoneService timeZoneService = AppTimeZoneService(
        deviceTimeZoneResolver: () async => 'Asia/Manila',
      );
      await timeZoneService.initialize();

      final AppDependencies dependencies = AppDependencies(
        database: AppDatabase.forTesting(NativeDatabase.memory()),
        timeZoneService: timeZoneService,
        reminderNotificationService: _NoopNotificationService(),
        appInfoService: PackageAppInfoService(
          loader: () async => PackageInfo(
            appName: AppStrings.appTitle,
            packageName: 'com.greg.keysi_notes',
            version: '1.1.0',
            buildNumber: '1',
          ),
        ),
        appUpdateService: updateService,
      );
      await dependencies.seed();
      return dependencies;
    }

    testWidgets(
      'shows sidebar badge, New version is out card, release notes sheet, download progress, and auto-resumes install after permission grant',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final Completer<String> downloadCompleter = Completer<String>();
        final _FakeUiAppUpdateService updateService = _FakeUiAppUpdateService(
          nextCheckResult: const AppUpdateCheckResult(
            currentVersion: '1.1.0',
            availableUpdate: _releaseV120,
          ),
          nextInstallOutcome: AppUpdateInstallOutcome.permissionRequired,
          canInstall: false,
        )..downloadCompleter = downloadCompleter;

        final AppDependencies dependencies = (await tester.runAsync(
          () => createDependencies(updateService),
        ))!;
        addTearDown(() async {
          await dependencies.dispose();
        });

        final GoRouter router = appRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          KeysiNotesApp(
            dependencies: dependencies,
            initialThemeMode: AppThemeMode.light,
            router: router,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.sidebarTooltip));
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey<String>(AppStrings.sidebarSettingsUpdateBadgeKey),
          ),
          findsOneWidget,
        );

        await tester.tap(find.text(AppStrings.sidebarSettingsTitle));
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsUpdateBannerKey),
          ),
          findsOneWidget,
        );
        expect(find.text(AppStrings.appUpdateAvailableTitle), findsOneWidget);
        expect(find.text('v1.2.0'), findsOneWidget);
        expect(find.text(AppStrings.appUpdateAvailableAction), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey<String>(
              AppStrings.settingsUpdateReleaseNotesButtonKey,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings.appUpdateReleaseNotesTitle),
          findsOneWidget,
        );
        expect(
          find.textContaining('Added in-app GitHub Release updates'),
          findsOneWidget,
        );

        await tester.tap(find.text(AppStrings.doneAction));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsUpdateActionButtonKey),
          ),
        );
        await tester.pump();

        expect(find.text(AppStrings.appUpdateDownloadingTitle), findsOneWidget);
        expect(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsUpdateProgressBarKey),
          ),
          findsOneWidget,
        );

        updateService.activeOnProgress?.call(
          const AppUpdateDownloadProgress(
            receivedBytes: 5242880,
            totalBytes: 10485760,
          ),
        );
        await tester.pump();
        expect(find.textContaining('50%'), findsOneWidget);

        downloadCompleter.complete('/cache/app_updates/keysi-notes-1.2.0.apk');
        await tester.pumpAndSettle();

        expect(updateService.installCount, equals(1));
        expect(
          find.text(AppStrings.appUpdatePermissionRequiredTitle),
          findsOneWidget,
        );

        updateService.canInstall = true;
        updateService.nextInstallOutcome =
            AppUpdateInstallOutcome.installerLaunched;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        await tester.pump();

        expect(updateService.installCount, equals(2));
        expect(find.text(AppStrings.appUpdateInstallingTitle), findsOneWidget);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        await tester.pump();

        expect(
          find.text(AppStrings.appUpdateReadyToInstallTitle),
          findsOneWidget,
        );
        expect(find.text(AppStrings.appUpdateInstallAction), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'manual Check for Updates tile detects up-to-date status and renders cleanly in dark mode',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final _FakeUiAppUpdateService updateService = _FakeUiAppUpdateService(
          nextCheckResult: const AppUpdateCheckResult(currentVersion: '1.1.0'),
        );
        final AppDependencies dependencies = (await tester.runAsync(
          () => createDependencies(updateService),
        ))!;
        addTearDown(() async {
          await dependencies.dispose();
        });

        final GoRouter router = appRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          KeysiNotesApp(
            dependencies: dependencies,
            initialThemeMode: AppThemeMode.dark,
            router: router,
          ),
        );
        await tester.pumpAndSettle();

        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>(AppStrings.settingsUpdateBannerKey),
          ),
          findsNothing,
        );

        final Finder checkTile = find.byKey(
          const ValueKey<String>(AppStrings.settingsCheckUpdatesTileKey),
        );
        await tester.scrollUntilVisible(checkTile, 200);
        expect(checkTile, findsOneWidget);
        expect(find.text('Up to date (v1.1.0)'), findsOneWidget);

        await tester.tap(checkTile);
        await tester.pumpAndSettle();

        expect(updateService.checkCount, equals(2));
        expect(find.text(AppStrings.appUpdateUpToDateFeedback), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
