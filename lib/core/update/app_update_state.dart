part of 'app_update_cubit.dart';

enum AppUpdateStatus {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  installing,
  permissionRequired,
  readyToInstall,
  error,
}

class AppUpdateFeedback extends Equatable {
  final String message;
  final bool isError;
  final int sequence;

  const AppUpdateFeedback({
    required this.message,
    this.isError = false,
    required this.sequence,
  });

  @override
  List<Object?> get props => <Object?>[message, isError, sequence];
}

class AppUpdateState extends Equatable {
  final AppUpdateStatus status;
  final String currentVersion;
  final AppUpdateRelease? availableRelease;
  final AppUpdateDownloadProgress? downloadProgress;
  final String? downloadedFilePath;
  final String? downloadedVersion;
  final String? errorMessage;
  final AppUpdateFeedback? feedback;

  const AppUpdateState({
    this.status = AppUpdateStatus.idle,
    this.currentVersion = '',
    this.availableRelease,
    this.downloadProgress,
    this.downloadedFilePath,
    this.downloadedVersion,
    this.errorMessage,
    this.feedback,
  });

  bool get hasAvailableUpdate => availableRelease != null;

  bool get isChecking => status == AppUpdateStatus.checking;

  bool get isDownloading => status == AppUpdateStatus.downloading;

  bool get isInstalling => status == AppUpdateStatus.installing;

  bool get isBusy => isChecking || isDownloading || isInstalling;

  bool get showUpdateCard =>
      availableRelease != null &&
      (status == AppUpdateStatus.available ||
          status == AppUpdateStatus.downloading ||
          status == AppUpdateStatus.installing ||
          status == AppUpdateStatus.permissionRequired ||
          status == AppUpdateStatus.readyToInstall ||
          status == AppUpdateStatus.error);

  bool get hasDownloadedApk =>
      downloadedFilePath != null &&
      availableRelease != null &&
      downloadedVersion == availableRelease!.version;

  double? get progressFraction => downloadProgress?.fraction;

  String get progressLabel {
    final AppUpdateDownloadProgress? progress = downloadProgress;
    if (progress == null) {
      return AppStrings.appUpdateDownloadingIndeterminateLabel;
    }

    final double? fraction = progress.fraction;
    final int? totalBytes = progress.totalBytes;
    if (fraction != null && totalBytes != null) {
      final int percent = (fraction * AppDimensions.percentageMultiplier)
          .round();
      return AppStrings.appUpdateDownloadProgressLabel(
        percent: percent,
        receivedLabel: AppStrings.appUpdateSizeLabel(progress.receivedBytes),
        totalLabel: AppStrings.appUpdateSizeLabel(totalBytes),
      );
    }

    if (progress.receivedBytes > 0) {
      return AppStrings.appUpdateDownloadReceivedOnlyLabel(
        AppStrings.appUpdateSizeLabel(progress.receivedBytes),
      );
    }

    return AppStrings.appUpdateDownloadingIndeterminateLabel;
  }

  String get checkTileSubtitle {
    if (isChecking) {
      return AppStrings.settingsCheckingForUpdatesSubtitle;
    }
    if (status == AppUpdateStatus.upToDate) {
      return AppStrings.appUpdateUpToDateWithVersion(currentVersion);
    }
    return AppStrings.settingsCheckForUpdatesSubtitle;
  }

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    String? currentVersion,
    AppUpdateRelease? Function()? availableRelease,
    AppUpdateDownloadProgress? Function()? downloadProgress,
    String? Function()? downloadedFilePath,
    String? Function()? downloadedVersion,
    String? Function()? errorMessage,
    AppUpdateFeedback? Function()? feedback,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      currentVersion: currentVersion ?? this.currentVersion,
      availableRelease: availableRelease != null
          ? availableRelease()
          : this.availableRelease,
      downloadProgress: downloadProgress != null
          ? downloadProgress()
          : this.downloadProgress,
      downloadedFilePath: downloadedFilePath != null
          ? downloadedFilePath()
          : this.downloadedFilePath,
      downloadedVersion: downloadedVersion != null
          ? downloadedVersion()
          : this.downloadedVersion,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      feedback: feedback != null ? feedback() : this.feedback,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    currentVersion,
    availableRelease,
    downloadProgress,
    downloadedFilePath,
    downloadedVersion,
    errorMessage,
    feedback,
  ];
}
