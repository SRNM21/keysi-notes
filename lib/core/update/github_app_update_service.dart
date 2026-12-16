import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/update/app_update_installer.dart';
import 'package:keysi_notes/core/update/app_version_comparator.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

typedef HttpClientFactory = HttpClient Function();
typedef CacheDirectoryProvider = Future<Directory> Function();
typedef DownloadUriValidator = bool Function(Uri uri);

class GitHubAppUpdateService implements AppUpdateService {
  final AppInfoService _appInfoService;
  final AppUpdateInstaller _installer;
  final HttpClientFactory _httpClientFactory;
  final CacheDirectoryProvider _cacheDirectoryProvider;
  final Uri? _latestReleaseUriOverride;
  final DownloadUriValidator _downloadUriValidator;

  AppUpdateCheckResult? _cachedCheckResult;
  HttpClient? _activeDownloadClient;
  bool _isDownloadCancelled = false;

  GitHubAppUpdateService({
    required AppInfoService appInfoService,
    AppUpdateInstaller? installer,
    HttpClientFactory? httpClientFactory,
    CacheDirectoryProvider? cacheDirectoryProvider,
    Uri? latestReleaseUri,
    DownloadUriValidator? downloadUriValidator,
  }) : _appInfoService = appInfoService,
       _installer = installer ?? MethodChannelAppUpdateInstaller(),
       _httpClientFactory = httpClientFactory ?? HttpClient.new,
       _cacheDirectoryProvider =
           cacheDirectoryProvider ?? getTemporaryDirectory,
       _latestReleaseUriOverride = latestReleaseUri,
       _downloadUriValidator =
           downloadUriValidator ?? _isTrustedGitHubDownloadUri;

  bool get _isTestEnvironment =>
      !kIsWeb &&
      Platform.environment.containsKey(SecurityConfig.flutterTestEnvKey);

  Uri get _latestReleaseUri =>
      _latestReleaseUriOverride ??
      Uri.https(
        SecurityConfig.appUpdateGitHubApiHost,
        SecurityConfig.appUpdateGitHubLatestReleasePath,
      );

  static final RegExp _unsafeFileNameChars = RegExp('[^A-Za-z0-9._-]');

  static bool _matchesToken(String lowerFileName, String token) {
    final RegExp pattern = RegExp(
      '(^|[^a-z0-9_])${RegExp.escape(token)}(\$|[^a-z0-9_])',
    );
    return pattern.hasMatch(lowerFileName);
  }

  static String? _detectApkAbi(String lowerFileName) {
    for (final String token in SecurityConfig.appUpdateKnownAbiTokens) {
      if (_matchesToken(lowerFileName, token)) {
        return token;
      }
    }
    return null;
  }

  static bool _isTrustedGitHubDownloadUri(Uri uri) {
    if (uri.scheme.toLowerCase() != SecurityConfig.appUpdateHttpsScheme) {
      return false;
    }
    final String host = uri.host.toLowerCase();
    return host == SecurityConfig.appUpdateGitHubWebHost ||
        host == SecurityConfig.appUpdateGitHubApiHost ||
        host.endsWith(SecurityConfig.appUpdateGitHubUserContentSuffix);
  }

  @override
  Future<AppUpdateCheckResult> checkForUpdate({
    bool forceRefresh = false,
  }) async {
    final AppVersionInfo versionInfo = await _appInfoService.getVersionInfo();
    final String currentVersion = versionInfo.version.trim();

    if (_isTestEnvironment && _latestReleaseUriOverride == null) {
      return AppUpdateCheckResult(currentVersion: currentVersion);
    }

    if (!forceRefresh && _cachedCheckResult != null) {
      return _cachedCheckResult!;
    }

    final HttpClient client = _httpClientFactory();
    client.connectionTimeout = AppDimensions.appUpdateCheckTimeout;

    try {
      final HttpClientRequest request = await client
          .getUrl(_latestReleaseUri)
          .timeout(AppDimensions.appUpdateCheckTimeout);
      request.headers.set(
        HttpHeaders.acceptHeader,
        SecurityConfig.appUpdateAcceptHeaderValue,
      );
      request.headers.set(
        SecurityConfig.appUpdateApiVersionHeaderName,
        SecurityConfig.appUpdateApiVersionHeaderValue,
      );
      request.headers.set(
        HttpHeaders.userAgentHeader,
        _userAgent(currentVersion),
      );

      final HttpClientResponse response = await request.close().timeout(
        AppDimensions.appUpdateCheckTimeout,
      );
      final String body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(AppDimensions.appUpdateCheckTimeout);

      if (response.statusCode == AppDimensions.httpStatusNotFound) {
        final AppUpdateCheckResult result = AppUpdateCheckResult(
          currentVersion: currentVersion,
        );
        _cachedCheckResult = result;
        return result;
      }

      if (response.statusCode == AppDimensions.httpStatusForbidden ||
          response.statusCode == AppDimensions.httpStatusTooManyRequests) {
        throw const AppUpdateException(AppStrings.appUpdateRateLimitedError);
      }

      if (response.statusCode != AppDimensions.httpStatusOk) {
        throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
      }

      final Object? decoded = jsonDecode(body);
      if (decoded is! Map<String, Object?>) {
        throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
      }

      final bool isDraft =
          decoded[SecurityConfig.appUpdateReleaseDraftKey] == true;
      final bool isPrerelease =
          decoded[SecurityConfig.appUpdateReleasePrereleaseKey] == true;
      if (isDraft || isPrerelease) {
        final AppUpdateCheckResult result = AppUpdateCheckResult(
          currentVersion: currentVersion,
        );
        _cachedCheckResult = result;
        return result;
      }

      final String tagName =
          (decoded[SecurityConfig.appUpdateReleaseTagNameKey] as String? ?? '')
              .trim();
      if (tagName.isEmpty) {
        final AppUpdateCheckResult result = AppUpdateCheckResult(
          currentVersion: currentVersion,
        );
        _cachedCheckResult = result;
        return result;
      }

      if (currentVersion.isNotEmpty &&
          !AppVersionComparator.isNewer(
            currentVersion: currentVersion,
            candidateVersion: tagName,
            currentBuildNumber: versionInfo.buildNumber,
          )) {
        final AppUpdateCheckResult result = AppUpdateCheckResult(
          currentVersion: currentVersion,
        );
        _cachedCheckResult = result;
        return result;
      }

      final List<String> supportedAbis = await _installer.getSupportedAbis();
      final _ParsedApkAsset? selectedAsset = _selectBestApkAsset(
        decoded[SecurityConfig.appUpdateReleaseAssetsKey],
        supportedAbis,
      );
      if (selectedAsset == null) {
        throw const AppUpdateException(AppStrings.appUpdateNoApkAssetError);
      }

      final String rawName =
          (decoded[SecurityConfig.appUpdateReleaseNameKey] as String? ?? '')
              .trim();
      final String releaseNotes =
          (decoded[SecurityConfig.appUpdateReleaseBodyKey] as String? ?? '')
              .trim();
      final String htmlUrl =
          (decoded[SecurityConfig.appUpdateReleaseHtmlUrlKey] as String? ?? '')
              .trim();
      final String rawPublishedAt =
          (decoded[SecurityConfig.appUpdateReleasePublishedAtKey] as String? ??
                  '')
              .trim();

      final AppUpdateRelease release = AppUpdateRelease(
        version: AppVersionComparator.normalizeDisplayVersion(tagName),
        tagName: tagName,
        releaseName: rawName.isNotEmpty ? rawName : tagName,
        releaseNotes: releaseNotes,
        downloadUrl: selectedAsset.downloadUrl,
        assetName: selectedAsset.name,
        assetSizeBytes: selectedAsset.sizeBytes,
        sha256Digest: selectedAsset.sha256Digest,
        publishedAt: DateTime.tryParse(rawPublishedAt),
        htmlUrl: htmlUrl,
      );

      final AppUpdateCheckResult result = AppUpdateCheckResult(
        currentVersion: currentVersion,
        availableUpdate: release,
      );
      _cachedCheckResult = result;
      return result;
    } on AppUpdateException {
      rethrow;
    } on TimeoutException {
      throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
    } on SocketException {
      throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
    } on HttpException {
      throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
    } on FormatException {
      throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
    } catch (_) {
      throw const AppUpdateException(AppStrings.appUpdateCheckFailedError);
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<String> downloadUpdate(
    AppUpdateRelease release, {
    required void Function(AppUpdateDownloadProgress progress) onProgress,
  }) async {
    final Uri? initialUri = Uri.tryParse(release.downloadUrl);
    if (initialUri == null || !_downloadUriValidator(initialUri)) {
      throw const AppUpdateException(AppStrings.appUpdateInvalidDownloadError);
    }

    _isDownloadCancelled = false;
    final Directory cacheRoot = await _cacheDirectoryProvider();
    final Directory updatesDir = Directory(
      p.join(cacheRoot.path, SecurityConfig.appUpdateCacheDirectoryName),
    );
    await updatesDir.create(recursive: true);

    final String safeFileName = _sanitizeApkFileName(release.assetName);
    final File finalFile = File(p.join(updatesDir.path, safeFileName));
    final File partFile = File(
      p.join(
        updatesDir.path,
        '$safeFileName${SecurityConfig.appUpdatePartExtension}',
      ),
    );

    if (partFile.existsSync()) {
      await partFile.delete();
    }

    final AppVersionInfo versionInfo = await _appInfoService.getVersionInfo();
    final HttpClient client = _httpClientFactory();
    client.connectionTimeout = AppDimensions.appUpdateDownloadConnectTimeout;
    _activeDownloadClient = client;

    IOSink? fileSink;

    try {
      final HttpClientResponse response = await _openDownloadResponse(
        client: client,
        initialUri: initialUri,
        userAgent: _userAgent(versionInfo.version.trim()),
      );

      if (_isDownloadCancelled) {
        throw const AppUpdateCancelledException();
      }

      final int? totalBytes = response.contentLength > 0
          ? response.contentLength
          : (release.assetSizeBytes != null && release.assetSizeBytes! > 0
                ? release.assetSizeBytes
                : null);

      fileSink = partFile.openWrite();
      final HashSink? sha256Sink = release.sha256Digest != null
          ? Sha256().newHashSink()
          : null;
      final List<int> headerBytes = <int>[];

      int receivedBytes = 0;
      int lastReportedBytes = 0;
      double lastReportedFraction = 0;

      onProgress(
        AppUpdateDownloadProgress(receivedBytes: 0, totalBytes: totalBytes),
      );

      await for (final List<int> chunk in response) {
        if (_isDownloadCancelled) {
          throw const AppUpdateCancelledException();
        }
        if (chunk.isEmpty) {
          continue;
        }

        if (headerBytes.length < SecurityConfig.appUpdateMinApkHeaderLength) {
          final int needed =
              SecurityConfig.appUpdateMinApkHeaderLength - headerBytes.length;
          headerBytes.addAll(chunk.take(needed));
        }

        fileSink.add(chunk);
        sha256Sink?.add(chunk);
        receivedBytes += chunk.length;

        final AppUpdateDownloadProgress currentProgress =
            AppUpdateDownloadProgress(
              receivedBytes: receivedBytes,
              totalBytes: totalBytes,
            );
        final double? fraction = currentProgress.fraction;
        final bool shouldEmit = fraction != null
            ? (fraction - lastReportedFraction >=
                      AppDimensions.appUpdateDownloadProgressMinDeltaFraction ||
                  fraction >= 1)
            : (receivedBytes - lastReportedBytes >=
                  AppDimensions.appUpdateDownloadProgressMinDeltaBytes);

        if (shouldEmit) {
          lastReportedBytes = receivedBytes;
          if (fraction != null) {
            lastReportedFraction = fraction;
          }
          onProgress(currentProgress);
        }
      }

      if (_isDownloadCancelled) {
        throw const AppUpdateCancelledException();
      }

      await fileSink.flush();
      await fileSink.close();
      fileSink = null;

      onProgress(
        AppUpdateDownloadProgress(
          receivedBytes: receivedBytes,
          totalBytes: totalBytes ?? receivedBytes,
        ),
      );

      await _verifyDownloadedApk(
        receivedBytes: receivedBytes,
        headerBytes: headerBytes,
        release: release,
        sha256Sink: sha256Sink,
      );

      await _deletePreviousApkFiles(updatesDir, exceptPath: finalFile.path);
      if (finalFile.existsSync()) {
        await finalFile.delete();
      }
      await partFile.rename(finalFile.path);

      return finalFile.path;
    } on AppUpdateCancelledException {
      await _safeCloseAndDelete(fileSink, partFile);
      rethrow;
    } on AppUpdateException {
      await _safeCloseAndDelete(fileSink, partFile);
      rethrow;
    } catch (_) {
      await _safeCloseAndDelete(fileSink, partFile);
      if (_isDownloadCancelled) {
        throw const AppUpdateCancelledException();
      }
      throw const AppUpdateException(AppStrings.appUpdateDownloadFailedError);
    } finally {
      if (identical(_activeDownloadClient, client)) {
        _activeDownloadClient = null;
      }
      client.close(force: true);
    }
  }

  @override
  Future<AppUpdateInstallOutcome> installUpdate(
    String apkFilePath, {
    required String targetVersion,
  }) async {
    final File apkFile = File(apkFilePath);
    if (!apkFile.existsSync()) {
      throw const AppUpdateException(AppStrings.appUpdateInvalidDownloadError);
    }
    return _installer.installApk(
      filePath: apkFilePath,
      targetVersion: targetVersion,
    );
  }

  @override
  Future<bool> canInstallUpdates() {
    return _installer.canRequestPackageInstalls();
  }

  @override
  void cancelDownload() {
    _isDownloadCancelled = true;
    final HttpClient? activeClient = _activeDownloadClient;
    _activeDownloadClient = null;
    activeClient?.close(force: true);
  }

  Future<HttpClientResponse> _openDownloadResponse({
    required HttpClient client,
    required Uri initialUri,
    required String userAgent,
  }) async {
    Uri currentUri = initialUri;

    for (int hop = 0; hop <= SecurityConfig.appUpdateMaxRedirects; hop++) {
      if (_isDownloadCancelled) {
        throw const AppUpdateCancelledException();
      }

      final HttpClientRequest request = await client
          .getUrl(currentUri)
          .timeout(AppDimensions.appUpdateDownloadConnectTimeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);

      final HttpClientResponse response = await request.close().timeout(
        AppDimensions.appUpdateDownloadConnectTimeout,
      );

      final int status = response.statusCode;
      if (status >= AppDimensions.httpStatusRedirectMin &&
          status <= AppDimensions.httpStatusRedirectMax) {
        final String? location = response.headers.value(
          HttpHeaders.locationHeader,
        );
        await response.drain<void>();
        if (location == null || location.trim().isEmpty) {
          throw const AppUpdateException(
            AppStrings.appUpdateDownloadFailedError,
          );
        }
        final Uri nextUri = currentUri.resolve(location.trim());
        if (!_downloadUriValidator(nextUri)) {
          throw const AppUpdateException(
            AppStrings.appUpdateInvalidDownloadError,
          );
        }
        currentUri = nextUri;
        continue;
      }

      if (status != AppDimensions.httpStatusOk) {
        await response.drain<void>();
        throw const AppUpdateException(AppStrings.appUpdateDownloadFailedError);
      }

      return response;
    }

    throw const AppUpdateException(AppStrings.appUpdateDownloadFailedError);
  }

  Future<void> _verifyDownloadedApk({
    required int receivedBytes,
    required List<int> headerBytes,
    required AppUpdateRelease release,
    required HashSink? sha256Sink,
  }) async {
    if (receivedBytes < SecurityConfig.appUpdateMinApkHeaderLength) {
      throw const AppUpdateException(AppStrings.appUpdateInvalidDownloadError);
    }

    if (!_hasZipMagicHeader(headerBytes)) {
      throw const AppUpdateException(AppStrings.appUpdateInvalidDownloadError);
    }

    if (release.assetSizeBytes != null &&
        release.assetSizeBytes! > 0 &&
        receivedBytes != release.assetSizeBytes) {
      throw const AppUpdateException(AppStrings.appUpdateInvalidDownloadError);
    }

    if (sha256Sink != null && release.sha256Digest != null) {
      sha256Sink.close();
      final Hash hash = await sha256Sink.hash();
      final String actualHex = _bytesToHex(hash.bytes);
      if (actualHex != release.sha256Digest!.toLowerCase()) {
        throw const AppUpdateException(
          AppStrings.appUpdateInvalidDownloadError,
        );
      }
    }
  }

  bool _hasZipMagicHeader(List<int> headerBytes) {
    if (headerBytes.length < SecurityConfig.appUpdateApkZipMagicBytes.length) {
      return false;
    }
    for (int i = 0; i < SecurityConfig.appUpdateApkZipMagicBytes.length; i++) {
      if (headerBytes[i] != SecurityConfig.appUpdateApkZipMagicBytes[i]) {
        return false;
      }
    }
    return true;
  }

  String _bytesToHex(List<int> bytes) {
    final StringBuffer buffer = StringBuffer();
    for (final int byte in bytes) {
      buffer.write(
        byte
            .toRadixString(SecurityConfig.hexRadix)
            .padLeft(SecurityConfig.hexBytePadWidth, SecurityConfig.hexPadChar),
      );
    }
    return buffer.toString();
  }

  Future<void> _deletePreviousApkFiles(
    Directory updatesDir, {
    required String exceptPath,
  }) async {
    if (!updatesDir.existsSync()) {
      return;
    }
    await for (final FileSystemEntity entity in updatesDir.list()) {
      if (entity is File &&
          entity.path != exceptPath &&
          entity.path.toLowerCase().endsWith(
            SecurityConfig.appUpdateApkExtension,
          )) {
        try {
          await entity.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _safeCloseAndDelete(IOSink? sink, File partFile) async {
    if (sink != null) {
      try {
        await sink.close();
      } catch (_) {}
    }
    if (partFile.existsSync()) {
      try {
        await partFile.delete();
      } catch (_) {}
    }
  }

  _ParsedApkAsset? _selectBestApkAsset(
    Object? rawAssets,
    List<String> supportedAbis,
  ) {
    if (rawAssets is! List<Object?>) {
      return null;
    }

    final List<_ParsedApkAsset> candidates = <_ParsedApkAsset>[];
    for (final Object? entry in rawAssets) {
      if (entry is! Map<String, Object?>) {
        continue;
      }

      final String name =
          (entry[SecurityConfig.appUpdateAssetNameKey] as String? ?? '').trim();
      final String downloadUrl =
          (entry[SecurityConfig.appUpdateAssetDownloadUrlKey] as String? ?? '')
              .trim();
      if (name.isEmpty ||
          !name.toLowerCase().endsWith(SecurityConfig.appUpdateApkExtension) ||
          downloadUrl.isEmpty) {
        continue;
      }

      final Uri? parsedUri = Uri.tryParse(downloadUrl);
      if (parsedUri == null || !_downloadUriValidator(parsedUri)) {
        continue;
      }

      final Object? rawSize = entry[SecurityConfig.appUpdateAssetSizeKey];
      final int? sizeBytes = rawSize is int ? rawSize : null;

      final String rawDigest =
          (entry[SecurityConfig.appUpdateAssetDigestKey] as String? ?? '')
              .trim();
      final String? sha256Digest =
          rawDigest.toLowerCase().startsWith(
            SecurityConfig.appUpdateSha256DigestPrefix,
          )
          ? rawDigest
                .substring(SecurityConfig.appUpdateSha256DigestPrefix.length)
                .trim()
                .toLowerCase()
          : null;

      candidates.add(
        _ParsedApkAsset(
          name: name,
          downloadUrl: downloadUrl,
          sizeBytes: sizeBytes,
          sha256Digest: sha256Digest?.isNotEmpty == true ? sha256Digest : null,
        ),
      );
    }

    if (candidates.isEmpty) {
      return null;
    }

    for (final String abi in supportedAbis) {
      final String abiLower = abi.toLowerCase();
      for (final _ParsedApkAsset asset in candidates) {
        if (_detectApkAbi(asset.name.toLowerCase()) == abiLower) {
          return asset;
        }
      }
    }

    for (final _ParsedApkAsset asset in candidates) {
      if (_matchesToken(
        asset.name.toLowerCase(),
        SecurityConfig.appUpdateUniversalToken,
      )) {
        return asset;
      }
    }

    for (final _ParsedApkAsset asset in candidates) {
      if (_detectApkAbi(asset.name.toLowerCase()) == null) {
        return asset;
      }
    }

    if (supportedAbis.isEmpty) {
      return candidates.first;
    }

    return null;
  }

  String _sanitizeApkFileName(String rawName) {
    final String baseName = p.basename(rawName).trim();
    final String cleaned = baseName.replaceAll(_unsafeFileNameChars, '_');
    if (cleaned.isEmpty ||
        !cleaned.toLowerCase().endsWith(SecurityConfig.appUpdateApkExtension)) {
      return SecurityConfig.appUpdateFallbackFileName;
    }
    return cleaned;
  }

  String _userAgent(String version) {
    if (version.isEmpty) {
      return SecurityConfig.appUpdateUserAgentPrefix;
    }
    return '${SecurityConfig.appUpdateUserAgentPrefix}/$version';
  }
}

class _ParsedApkAsset {
  final String name;
  final String downloadUrl;
  final int? sizeBytes;
  final String? sha256Digest;

  const _ParsedApkAsset({
    required this.name,
    required this.downloadUrl,
    this.sizeBytes,
    this.sha256Digest,
  });
}
