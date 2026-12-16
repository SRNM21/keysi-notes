import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';

part 'app_update_state.dart';

class AppUpdateCubit extends Cubit<AppUpdateState> {
  final AppUpdateService _updateService;
  int _feedbackSequence = 0;
  bool _cancelRequested = false;

  AppUpdateCubit({required AppUpdateService updateService})
    : _updateService = updateService,
      super(const AppUpdateState());

  AppUpdateFeedback _nextFeedback(String message, {bool isError = false}) {
    _feedbackSequence++;
    return AppUpdateFeedback(
      message: message,
      isError: isError,
      sequence: _feedbackSequence,
    );
  }

  Future<void> checkForUpdate({bool userInitiated = false}) async {
    if (state.isBusy) {
      return;
    }
    if (!userInitiated && state.hasAvailableUpdate) {
      return;
    }

    final AppUpdateState previousState = state;
    emit(
      state.copyWith(
        status: AppUpdateStatus.checking,
        errorMessage: () => null,
      ),
    );

    try {
      final AppUpdateCheckResult result = await _updateService.checkForUpdate(
        forceRefresh: userInitiated,
      );
      if (isClosed) {
        return;
      }

      final AppUpdateRelease? release = result.availableUpdate;
      if (release != null) {
        final bool reuseDownloaded =
            previousState.downloadedFilePath != null &&
            previousState.downloadedVersion == release.version;
        emit(
          state.copyWith(
            status: reuseDownloaded
                ? AppUpdateStatus.readyToInstall
                : AppUpdateStatus.available,
            currentVersion: result.currentVersion,
            availableRelease: () => release,
            downloadProgress: () => null,
            downloadedFilePath: reuseDownloaded
                ? () => previousState.downloadedFilePath
                : () => null,
            downloadedVersion: reuseDownloaded
                ? () => previousState.downloadedVersion
                : () => null,
            errorMessage: () => null,
            feedback: userInitiated
                ? () => _nextFeedback(
                    AppStrings.appUpdateAvailableFeedback(release.version),
                  )
                : null,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AppUpdateStatus.upToDate,
          currentVersion: result.currentVersion,
          availableRelease: () => null,
          downloadProgress: () => null,
          downloadedFilePath: () => null,
          downloadedVersion: () => null,
          errorMessage: () => null,
          feedback: userInitiated
              ? () => _nextFeedback(AppStrings.appUpdateUpToDateFeedback)
              : null,
        ),
      );
    } on AppUpdateException catch (error) {
      if (isClosed) {
        return;
      }
      _emitCheckError(
        previousState: previousState,
        userInitiated: userInitiated,
        message: error.message,
      );
    } catch (_) {
      if (isClosed) {
        return;
      }
      _emitCheckError(
        previousState: previousState,
        userInitiated: userInitiated,
        message: AppStrings.appUpdateCheckFailedError,
      );
    }
  }

  void _emitCheckError({
    required AppUpdateState previousState,
    required bool userInitiated,
    required String message,
  }) {
    if (!userInitiated) {
      emit(
        previousState.copyWith(
          status: previousState.hasAvailableUpdate
              ? previousState.status
              : AppUpdateStatus.idle,
        ),
      );
      return;
    }

    emit(
      previousState.copyWith(
        status: previousState.hasAvailableUpdate
            ? AppUpdateStatus.available
            : AppUpdateStatus.idle,
        errorMessage: () => message,
        feedback: () => _nextFeedback(message, isError: true),
      ),
    );
  }

  Future<void> startUpdate() async {
    final AppUpdateRelease? release = state.availableRelease;
    if (release == null || state.isDownloading || state.isInstalling) {
      return;
    }

    if (state.hasDownloadedApk) {
      await _installDownloadedApk(
        apkFilePath: state.downloadedFilePath!,
        release: release,
      );
      return;
    }

    _cancelRequested = false;
    emit(
      state.copyWith(
        status: AppUpdateStatus.downloading,
        downloadProgress: () =>
            const AppUpdateDownloadProgress(receivedBytes: 0),
        errorMessage: () => null,
      ),
    );

    try {
      final String apkFilePath = await _updateService.downloadUpdate(
        release,
        onProgress: (AppUpdateDownloadProgress progress) {
          if (isClosed || _cancelRequested) {
            return;
          }
          emit(
            state.copyWith(
              status: AppUpdateStatus.downloading,
              downloadProgress: () => progress,
            ),
          );
        },
      );

      if (isClosed || _cancelRequested) {
        return;
      }

      emit(
        state.copyWith(
          downloadedFilePath: () => apkFilePath,
          downloadedVersion: () => release.version,
        ),
      );

      await _installDownloadedApk(apkFilePath: apkFilePath, release: release);
    } on AppUpdateCancelledException {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AppUpdateStatus.available,
          downloadProgress: () => null,
          errorMessage: () => null,
        ),
      );
    } on AppUpdateException catch (error) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AppUpdateStatus.error,
          downloadProgress: () => null,
          errorMessage: () => error.message,
          feedback: () => _nextFeedback(error.message, isError: true),
        ),
      );
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AppUpdateStatus.error,
          downloadProgress: () => null,
          errorMessage: () => AppStrings.appUpdateDownloadFailedError,
          feedback: () => _nextFeedback(
            AppStrings.appUpdateDownloadFailedError,
            isError: true,
          ),
        ),
      );
    }
  }

  void cancelDownload() {
    if (!state.isDownloading) {
      return;
    }
    _cancelRequested = true;
    _updateService.cancelDownload();
    emit(
      state.copyWith(
        status: AppUpdateStatus.available,
        downloadProgress: () => null,
        errorMessage: () => null,
      ),
    );
  }

  Future<void> installDownloadedUpdate() async {
    final AppUpdateRelease? release = state.availableRelease;
    final String? filePath = state.downloadedFilePath;
    if (release == null || state.isDownloading || state.isInstalling) {
      return;
    }
    if (filePath == null || state.downloadedVersion != release.version) {
      await startUpdate();
      return;
    }
    await _installDownloadedApk(apkFilePath: filePath, release: release);
  }

  Future<void> handleAppResumed() async {
    if (isClosed) {
      return;
    }

    final AppUpdateRelease? release = state.availableRelease;
    final String? filePath = state.downloadedFilePath;

    if (state.status == AppUpdateStatus.permissionRequired &&
        release != null &&
        filePath != null) {
      final bool canInstall = await _updateService.canInstallUpdates();
      if (!isClosed && canInstall) {
        await _installDownloadedApk(apkFilePath: filePath, release: release);
      }
      return;
    }

    if (state.status == AppUpdateStatus.installing && filePath != null) {
      emit(
        state.copyWith(
          status: AppUpdateStatus.readyToInstall,
          downloadProgress: () => null,
        ),
      );
    }
  }

  Future<void> _installDownloadedApk({
    required String apkFilePath,
    required AppUpdateRelease release,
  }) async {
    emit(
      state.copyWith(
        status: AppUpdateStatus.installing,
        downloadProgress: () => null,
        downloadedFilePath: () => apkFilePath,
        downloadedVersion: () => release.version,
        errorMessage: () => null,
      ),
    );

    try {
      final AppUpdateInstallOutcome outcome = await _updateService
          .installUpdate(apkFilePath, targetVersion: release.version);
      if (isClosed) {
        return;
      }

      switch (outcome) {
        case AppUpdateInstallOutcome.installerLaunched:
          return;
        case AppUpdateInstallOutcome.permissionRequired:
          emit(
            state.copyWith(
              status: AppUpdateStatus.permissionRequired,
              feedback: () =>
                  _nextFeedback(AppStrings.appUpdatePermissionFeedback),
            ),
          );
        case AppUpdateInstallOutcome.unsupportedPlatform:
          emit(
            state.copyWith(
              status: AppUpdateStatus.error,
              errorMessage: () => AppStrings.appUpdateUnsupportedPlatformError,
              feedback: () => _nextFeedback(
                AppStrings.appUpdateUnsupportedPlatformError,
                isError: true,
              ),
            ),
          );
      }
    } on AppUpdateException catch (error) {
      if (isClosed) {
        return;
      }
      final bool clearCachedFile =
          error.message == AppStrings.appUpdateInvalidDownloadError;
      emit(
        state.copyWith(
          status: AppUpdateStatus.error,
          downloadedFilePath: clearCachedFile ? () => null : null,
          downloadedVersion: clearCachedFile ? () => null : null,
          errorMessage: () => error.message,
          feedback: () => _nextFeedback(error.message, isError: true),
        ),
      );
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AppUpdateStatus.error,
          errorMessage: () => AppStrings.appUpdateInstallFailedError,
          feedback: () => _nextFeedback(
            AppStrings.appUpdateInstallFailedError,
            isError: true,
          ),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _cancelRequested = true;
    _updateService.cancelDownload();
    return super.close();
  }
}
