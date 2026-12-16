import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/update/app_update_cubit.dart';

class _ControllableAppUpdateService implements AppUpdateService {
  AppUpdateCheckResult checkResult;
  Exception? checkError;
  Exception? downloadError;
  AppUpdateInstallOutcome installOutcome;
  bool canInstall;
  int downloadCalls = 0;
  int installCalls = 0;
  bool cancelCalled = false;
  Completer<String>? downloadCompleter;
  void Function(AppUpdateDownloadProgress progress)? activeOnProgress;

  _ControllableAppUpdateService({
    AppUpdateCheckResult? checkResult,
    this.installOutcome = AppUpdateInstallOutcome.installerLaunched,
    this.canInstall = true,
  }) : checkResult =
           checkResult ?? const AppUpdateCheckResult(currentVersion: '1.1.0');

  @override
  Future<AppUpdateCheckResult> checkForUpdate({
    bool forceRefresh = false,
  }) async {
    if (checkError != null) {
      throw checkError!;
    }
    return checkResult;
  }

  @override
  Future<String> downloadUpdate(
    AppUpdateRelease release, {
    required void Function(AppUpdateDownloadProgress progress) onProgress,
  }) async {
    downloadCalls++;
    activeOnProgress = onProgress;
    if (downloadError != null) {
      throw downloadError!;
    }
    if (downloadCompleter != null) {
      return downloadCompleter!.future;
    }
    onProgress(
      const AppUpdateDownloadProgress(receivedBytes: 500, totalBytes: 1000),
    );
    onProgress(
      const AppUpdateDownloadProgress(receivedBytes: 1000, totalBytes: 1000),
    );
    return '/cache/app_updates/keysi_notes_1.2.0.apk';
  }

  @override
  Future<AppUpdateInstallOutcome> installUpdate(
    String apkFilePath, {
    required String targetVersion,
  }) async {
    installCalls++;
    return installOutcome;
  }

  @override
  Future<bool> canInstallUpdates() async => canInstall;

  @override
  void cancelDownload() {
    cancelCalled = true;
    final Completer<String>? pending = downloadCompleter;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(const AppUpdateCancelledException());
    }
  }
}

const AppUpdateRelease _sampleRelease = AppUpdateRelease(
  version: '1.2.0',
  tagName: 'v1.2.0',
  releaseName: 'Version 1.2.0',
  releaseNotes: '- Faster notes\n- In-app updater',
  downloadUrl:
      'https://github.com/SRNM21/keysi-notes/releases/download/v1.2.0/app-release.apk',
  assetName: 'app-release.apk',
  assetSizeBytes: 1000,
);

void main() {
  group('AppUpdateCubit', () {
    test(
      'silent check errors stay idle without showing snackbar feedback',
      () async {
        final _ControllableAppUpdateService service =
            _ControllableAppUpdateService()
              ..checkError = const AppUpdateException(
                AppStrings.appUpdateCheckFailedError,
              );
        final AppUpdateCubit cubit = AppUpdateCubit(updateService: service);
        addTearDown(cubit.close);

        await cubit.checkForUpdate();

        expect(cubit.state.status, equals(AppUpdateStatus.idle));
        expect(cubit.state.feedback, isNull);
      },
    );

    test(
      'user-initiated check reports up-to-date and errors via feedback',
      () async {
        final _ControllableAppUpdateService service =
            _ControllableAppUpdateService();
        final AppUpdateCubit cubit = AppUpdateCubit(updateService: service);
        addTearDown(cubit.close);

        await cubit.checkForUpdate(userInitiated: true);
        expect(cubit.state.status, equals(AppUpdateStatus.upToDate));
        expect(
          cubit.state.feedback?.message,
          equals(AppStrings.appUpdateUpToDateFeedback),
        );
        expect(cubit.state.feedback?.isError, isFalse);

        service.checkError = const AppUpdateException(
          AppStrings.appUpdateRateLimitedError,
        );
        await cubit.checkForUpdate(userInitiated: true);
        expect(cubit.state.feedback?.isError, isTrue);
        expect(
          cubit.state.feedback?.message,
          equals(AppStrings.appUpdateRateLimitedError),
        );
      },
    );

    test(
      'downloads with progress, launches installer, and recovers cleanly when user cancels system installer',
      () async {
        final _ControllableAppUpdateService service =
            _ControllableAppUpdateService(
              checkResult: const AppUpdateCheckResult(
                currentVersion: '1.1.0',
                availableUpdate: _sampleRelease,
              ),
            );
        final AppUpdateCubit cubit = AppUpdateCubit(updateService: service);
        addTearDown(cubit.close);

        await cubit.checkForUpdate();
        expect(cubit.state.status, equals(AppUpdateStatus.available));
        expect(cubit.state.showUpdateCard, isTrue);

        await cubit.startUpdate();
        expect(service.downloadCalls, equals(1));
        expect(service.installCalls, equals(1));
        expect(cubit.state.status, equals(AppUpdateStatus.installing));

        await cubit.handleAppResumed();
        expect(cubit.state.status, equals(AppUpdateStatus.readyToInstall));

        await cubit.installDownloadedUpdate();
        expect(service.downloadCalls, equals(1));
        expect(service.installCalls, equals(2));
        expect(cubit.state.status, equals(AppUpdateStatus.installing));
      },
    );

    test(
      'auto-resumes install after user returns with unknown-app permission granted',
      () async {
        final _ControllableAppUpdateService service =
            _ControllableAppUpdateService(
              checkResult: const AppUpdateCheckResult(
                currentVersion: '1.1.0',
                availableUpdate: _sampleRelease,
              ),
              installOutcome: AppUpdateInstallOutcome.permissionRequired,
              canInstall: false,
            );
        final AppUpdateCubit cubit = AppUpdateCubit(updateService: service);
        addTearDown(cubit.close);

        await cubit.checkForUpdate();
        await cubit.startUpdate();

        expect(cubit.state.status, equals(AppUpdateStatus.permissionRequired));
        expect(service.installCalls, equals(1));

        await cubit.handleAppResumed();
        expect(cubit.state.status, equals(AppUpdateStatus.permissionRequired));
        expect(service.installCalls, equals(1));

        service.canInstall = true;
        service.installOutcome = AppUpdateInstallOutcome.installerLaunched;
        await cubit.handleAppResumed();

        expect(service.downloadCalls, equals(1));
        expect(service.installCalls, equals(2));
        expect(cubit.state.status, equals(AppUpdateStatus.installing));
      },
    );

    test(
      'cancelling an in-flight download returns cleanly to available state',
      () async {
        final _ControllableAppUpdateService service =
            _ControllableAppUpdateService(
              checkResult: const AppUpdateCheckResult(
                currentVersion: '1.1.0',
                availableUpdate: _sampleRelease,
              ),
            )..downloadCompleter = Completer<String>();
        final AppUpdateCubit cubit = AppUpdateCubit(updateService: service);
        addTearDown(cubit.close);

        await cubit.checkForUpdate();
        final Future<void> updateFuture = cubit.startUpdate();

        expect(cubit.state.status, equals(AppUpdateStatus.downloading));
        service.activeOnProgress?.call(
          const AppUpdateDownloadProgress(receivedBytes: 256, totalBytes: 1024),
        );
        expect(cubit.state.progressFraction, equals(0.25));

        cubit.cancelDownload();
        await updateFuture;

        expect(service.cancelCalled, isTrue);
        expect(cubit.state.status, equals(AppUpdateStatus.available));
        expect(cubit.state.downloadProgress, isNull);
      },
    );
  });
}
