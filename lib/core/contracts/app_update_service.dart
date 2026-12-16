import 'package:equatable/equatable.dart';

class AppUpdateRelease extends Equatable {
  final String version;
  final String tagName;
  final String releaseName;
  final String releaseNotes;
  final String downloadUrl;
  final String assetName;
  final int? assetSizeBytes;
  final String? sha256Digest;
  final DateTime? publishedAt;
  final String htmlUrl;

  const AppUpdateRelease({
    required this.version,
    required this.tagName,
    required this.releaseName,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.assetName,
    this.assetSizeBytes,
    this.sha256Digest,
    this.publishedAt,
    this.htmlUrl = '',
  });

  bool get hasReleaseNotes => releaseNotes.trim().isNotEmpty;

  @override
  List<Object?> get props => <Object?>[
    version,
    tagName,
    releaseName,
    releaseNotes,
    downloadUrl,
    assetName,
    assetSizeBytes,
    sha256Digest,
    publishedAt,
    htmlUrl,
  ];
}

class AppUpdateCheckResult extends Equatable {
  final String currentVersion;
  final AppUpdateRelease? availableUpdate;

  const AppUpdateCheckResult({
    required this.currentVersion,
    this.availableUpdate,
  });

  bool get hasUpdate => availableUpdate != null;

  @override
  List<Object?> get props => <Object?>[currentVersion, availableUpdate];
}

class AppUpdateDownloadProgress extends Equatable {
  final int receivedBytes;
  final int? totalBytes;

  const AppUpdateDownloadProgress({
    required this.receivedBytes,
    this.totalBytes,
  });

  double? get fraction {
    final int? total = totalBytes;
    if (total == null || total <= 0) {
      return null;
    }
    return (receivedBytes / total).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => <Object?>[receivedBytes, totalBytes];
}

enum AppUpdateInstallOutcome {
  installerLaunched,
  permissionRequired,
  unsupportedPlatform,
}

class AppUpdateException implements Exception {
  final String message;

  const AppUpdateException(this.message);

  @override
  String toString() => message;
}

class AppUpdateCancelledException implements Exception {
  const AppUpdateCancelledException();
}

abstract class AppUpdateService {
  Future<AppUpdateCheckResult> checkForUpdate({bool forceRefresh = false});

  Future<String> downloadUpdate(
    AppUpdateRelease release, {
    required void Function(AppUpdateDownloadProgress progress) onProgress,
  });

  Future<AppUpdateInstallOutcome> installUpdate(
    String apkFilePath, {
    required String targetVersion,
  });

  Future<bool> canInstallUpdates();

  void cancelDownload();
}
