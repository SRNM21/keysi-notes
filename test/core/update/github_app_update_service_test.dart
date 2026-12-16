import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/update/app_update_installer.dart';
import 'package:keysi_notes/core/update/github_app_update_service.dart';
import 'package:path/path.dart' as p;

class _FakeAppInfoService implements AppInfoService {
  AppVersionInfo info;

  _FakeAppInfoService(this.info);

  @override
  AppVersionInfo? get cachedVersionInfo => info;

  @override
  Future<AppVersionInfo> getVersionInfo() async => info;
}

class _FakeAppUpdateInstaller implements AppUpdateInstaller {
  List<String> abis = const <String>['arm64-v8a', 'armeabi-v7a'];
  bool allowInstalls = true;
  AppUpdateInstallOutcome nextOutcome =
      AppUpdateInstallOutcome.installerLaunched;
  String? lastInstalledPath;
  String? lastTargetVersion;

  @override
  Future<List<String>> getSupportedAbis() async => abis;

  @override
  Future<bool> canRequestPackageInstalls() async => allowInstalls;

  @override
  Future<AppUpdateInstallOutcome> installApk({
    required String filePath,
    required String targetVersion,
  }) async {
    lastInstalledPath = filePath;
    lastTargetVersion = targetVersion;
    return nextOutcome;
  }
}

Future<String> _sha256Hex(List<int> bytes) async {
  final Hash hash = await Sha256().hash(bytes);
  final StringBuffer buffer = StringBuffer();
  for (final int byte in hash.bytes) {
    buffer.write(
      byte
          .toRadixString(SecurityConfig.hexRadix)
          .padLeft(SecurityConfig.hexBytePadWidth, SecurityConfig.hexPadChar),
    );
  }
  return buffer.toString();
}

List<int> _fakeApkBytes(int bodyLength) {
  return <int>[
    ...SecurityConfig.appUpdateApkZipMagicBytes,
    ...List<int>.generate(bodyLength, (int i) => (i * 17 + 3) % 256),
  ];
}

void main() {
  group('GitHubAppUpdateService', () {
    late HttpServer server;
    late Directory tempDir;
    late _FakeAppInfoService appInfoService;
    late _FakeAppUpdateInstaller installer;
    late Future<void> Function(HttpRequest request) requestHandler;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('keysi_update_test_');
      appInfoService = _FakeAppInfoService(
        const AppVersionInfo(version: '1.1.0', buildNumber: '1'),
      );
      installer = _FakeAppUpdateInstaller();
      requestHandler = (HttpRequest request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      };

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((HttpRequest request) async {
        await requestHandler(request);
      });
    });

    tearDown(() async {
      await server.close(force: true);
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    Uri serverUri(String path) =>
        Uri.parse('http://127.0.0.1:${server.port}$path');

    GitHubAppUpdateService createService({bool allowLoopback = true}) {
      return GitHubAppUpdateService(
        appInfoService: appInfoService,
        installer: installer,
        cacheDirectoryProvider: () async => tempDir,
        latestReleaseUri: serverUri('/releases/latest'),
        downloadUriValidator: allowLoopback
            ? (Uri uri) => uri.host == '127.0.0.1'
            : null,
      );
    }

    test(
      'selects ABI-matching APK asset and sends required GitHub API headers',
      () async {
        String? receivedAccept;
        String? receivedApiVersion;
        String? receivedUserAgent;

        requestHandler = (HttpRequest request) async {
          receivedAccept = request.headers.value(HttpHeaders.acceptHeader);
          receivedApiVersion = request.headers.value(
            SecurityConfig.appUpdateApiVersionHeaderName,
          );
          receivedUserAgent = request.headers.value(
            HttpHeaders.userAgentHeader,
          );

          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, Object?>{
                'tag_name': 'v1.2.0',
                'name': 'Keysi Notes 1.2.0',
                'body': 'Added in-app GitHub updates.',
                'html_url':
                    'https://github.com/SRNM21/keysi-notes/releases/tag/v1.2.0',
                'draft': false,
                'prerelease': false,
                'assets': <Map<String, Object?>>[
                  <String, Object?>{
                    'name': 'app-armeabi-v7a-release.apk',
                    'browser_download_url': serverUri(
                      '/download/armeabi-v7a.apk',
                    ).toString(),
                    'size': 2048,
                  },
                  <String, Object?>{
                    'name': 'app-arm64-v8a-release.apk',
                    'browser_download_url': serverUri(
                      '/download/arm64-v8a.apk',
                    ).toString(),
                    'size': 4096,
                    'digest': 'sha256:abcdef0123456789',
                  },
                ],
              }),
            );
          await request.response.close();
        };

        final GitHubAppUpdateService service = createService();
        final AppUpdateCheckResult result = await service.checkForUpdate();

        expect(
          receivedAccept,
          equals(SecurityConfig.appUpdateAcceptHeaderValue),
        );
        expect(
          receivedApiVersion,
          equals(SecurityConfig.appUpdateApiVersionHeaderValue),
        );
        expect(receivedUserAgent, equals('KeysiNotes/1.1.0'));

        expect(result.hasUpdate, isTrue);
        expect(result.currentVersion, equals('1.1.0'));
        expect(result.availableUpdate?.version, equals('1.2.0'));
        expect(
          result.availableUpdate?.assetName,
          equals('app-arm64-v8a-release.apk'),
        );
        expect(
          result.availableUpdate?.sha256Digest,
          equals('abcdef0123456789'),
        );
      },
    );

    test(
      'does not match x86_64 APK on an x86-only device and falls back to universal APK',
      () async {
        installer.abis = const <String>['x86'];

        requestHandler = (HttpRequest request) async {
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, Object?>{
                'tag_name': 'v1.2.0',
                'assets': <Map<String, Object?>>[
                  <String, Object?>{
                    'name': 'app-x86_64-release.apk',
                    'browser_download_url': serverUri(
                      '/download/x86_64.apk',
                    ).toString(),
                  },
                  <String, Object?>{
                    'name': 'keysi-notes-v1.2.0.apk',
                    'browser_download_url': serverUri(
                      '/download/universal.apk',
                    ).toString(),
                  },
                ],
              }),
            );
          await request.response.close();
        };

        final GitHubAppUpdateService service = createService();
        final AppUpdateCheckResult result = await service.checkForUpdate();

        expect(
          result.availableUpdate?.assetName,
          equals('keysi-notes-v1.2.0.apk'),
        );
      },
    );

    test(
      'returns no update on 404 or when installed version is current',
      () async {
        final GitHubAppUpdateService service = createService();
        final AppUpdateCheckResult notFoundResult = await service
            .checkForUpdate(forceRefresh: true);
        expect(notFoundResult.hasUpdate, isFalse);

        requestHandler = (HttpRequest request) async {
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, Object?>{
                'tag_name': 'v1.1.0',
                'assets': <Map<String, Object?>>[
                  <String, Object?>{
                    'name': 'app-release.apk',
                    'browser_download_url': serverUri(
                      '/download/app.apk',
                    ).toString(),
                  },
                ],
              }),
            );
          await request.response.close();
        };

        final AppUpdateCheckResult upToDateResult = await service
            .checkForUpdate(forceRefresh: true);
        expect(upToDateResult.hasUpdate, isFalse);
      },
    );

    test('throws rate limit and missing APK asset errors clearly', () async {
      requestHandler = (HttpRequest request) async {
        request.response.statusCode = HttpStatus.forbidden;
        await request.response.close();
      };

      final GitHubAppUpdateService service = createService();
      await expectLater(
        service.checkForUpdate(forceRefresh: true),
        throwsA(
          isA<AppUpdateException>().having(
            (AppUpdateException e) => e.message,
            'message',
            equals(AppStrings.appUpdateRateLimitedError),
          ),
        ),
      );

      requestHandler = (HttpRequest request) async {
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<String, Object?>{
              'tag_name': 'v1.3.0',
              'assets': <Map<String, Object?>>[
                <String, Object?>{
                  'name': 'checksums.txt',
                  'browser_download_url': serverUri(
                    '/download/checksums.txt',
                  ).toString(),
                },
              ],
            }),
          );
        await request.response.close();
      };

      await expectLater(
        service.checkForUpdate(forceRefresh: true),
        throwsA(
          isA<AppUpdateException>().having(
            (AppUpdateException e) => e.message,
            'message',
            equals(AppStrings.appUpdateNoApkAssetError),
          ),
        ),
      );
    });

    test(
      'follows redirects, reports progress, verifies SHA-256 and ZIP header, cleans stale APKs, and installs',
      () async {
        final List<int> apkBytes = _fakeApkBytes(131072);
        final String digest = await _sha256Hex(apkBytes);

        final Directory updatesDir = Directory(
          p.join(tempDir.path, SecurityConfig.appUpdateCacheDirectoryName),
        );
        await updatesDir.create(recursive: true);
        final File staleApk = File(p.join(updatesDir.path, 'stale_old.apk'));
        await staleApk.writeAsBytes(_fakeApkBytes(32));

        requestHandler = (HttpRequest request) async {
          if (request.uri.path == '/download/redirect') {
            request.response.statusCode = HttpStatus.found;
            request.response.headers.set(
              HttpHeaders.locationHeader,
              '/cdn/keysi-v1.2.0.apk',
            );
            await request.response.close();
            return;
          }

          request.response.statusCode = HttpStatus.ok;
          request.response.contentLength = apkBytes.length;
          const int chunkSize = 16384;
          for (int offset = 0; offset < apkBytes.length; offset += chunkSize) {
            final int end = offset + chunkSize > apkBytes.length
                ? apkBytes.length
                : offset + chunkSize;
            request.response.add(apkBytes.sublist(offset, end));
            await request.response.flush();
          }
          await request.response.close();
        };

        final GitHubAppUpdateService service = createService();
        final List<AppUpdateDownloadProgress> progressEvents =
            <AppUpdateDownloadProgress>[];

        final String downloadedPath = await service.downloadUpdate(
          AppUpdateRelease(
            version: '1.2.0',
            tagName: 'v1.2.0',
            releaseName: 'v1.2.0',
            releaseNotes: '',
            downloadUrl: serverUri('/download/redirect').toString(),
            assetName: 'keysi-v1.2.0.apk',
            assetSizeBytes: apkBytes.length,
            sha256Digest: digest,
          ),
          onProgress: progressEvents.add,
        );

        expect(File(downloadedPath).existsSync(), isTrue);
        expect(staleApk.existsSync(), isFalse);
        expect(progressEvents.length, greaterThanOrEqualTo(2));
        expect(progressEvents.last.receivedBytes, equals(apkBytes.length));
        expect(progressEvents.last.fraction, equals(1));

        final AppUpdateInstallOutcome outcome = await service.installUpdate(
          downloadedPath,
          targetVersion: '1.2.0',
        );
        expect(outcome, equals(AppUpdateInstallOutcome.installerLaunched));
        expect(installer.lastInstalledPath, equals(downloadedPath));
        expect(installer.lastTargetVersion, equals('1.2.0'));
      },
    );

    test(
      'rejects invalid APK magic bytes and SHA-256 mismatch and removes partial file',
      () async {
        requestHandler = (HttpRequest request) async {
          final List<int> invalidBytes = utf8.encode('<html>not an apk</html>');
          request.response.statusCode = HttpStatus.ok;
          request.response.contentLength = invalidBytes.length;
          request.response.add(invalidBytes);
          await request.response.close();
        };

        final GitHubAppUpdateService service = createService();
        await expectLater(
          service.downloadUpdate(
            AppUpdateRelease(
              version: '1.2.0',
              tagName: 'v1.2.0',
              releaseName: 'v1.2.0',
              releaseNotes: '',
              downloadUrl: serverUri('/download/bad.apk').toString(),
              assetName: 'bad.apk',
            ),
            onProgress: (_) {},
          ),
          throwsA(
            isA<AppUpdateException>().having(
              (AppUpdateException e) => e.message,
              'message',
              equals(AppStrings.appUpdateInvalidDownloadError),
            ),
          ),
        );

        final Directory updatesDir = Directory(
          p.join(tempDir.path, SecurityConfig.appUpdateCacheDirectoryName),
        );
        expect(updatesDir.listSync(), isEmpty);

        final List<int> validZipBytes = _fakeApkBytes(64);
        requestHandler = (HttpRequest request) async {
          request.response.statusCode = HttpStatus.ok;
          request.response.contentLength = validZipBytes.length;
          request.response.add(validZipBytes);
          await request.response.close();
        };

        await expectLater(
          service.downloadUpdate(
            AppUpdateRelease(
              version: '1.2.0',
              tagName: 'v1.2.0',
              releaseName: 'v1.2.0',
              releaseNotes: '',
              downloadUrl: serverUri('/download/tampered.apk').toString(),
              assetName: 'tampered.apk',
              assetSizeBytes: validZipBytes.length,
              sha256Digest:
                  '0000000000000000000000000000000000000000000000000000000000000000',
            ),
            onProgress: (_) {},
          ),
          throwsA(
            isA<AppUpdateException>().having(
              (AppUpdateException e) => e.message,
              'message',
              equals(AppStrings.appUpdateInvalidDownloadError),
            ),
          ),
        );
        expect(updatesDir.listSync(), isEmpty);
      },
    );

    test('rejects untrusted non-GitHub download URLs by default', () async {
      final GitHubAppUpdateService service = createService(
        allowLoopback: false,
      );

      await expectLater(
        service.downloadUpdate(
          const AppUpdateRelease(
            version: '1.2.0',
            tagName: 'v1.2.0',
            releaseName: 'v1.2.0',
            releaseNotes: '',
            downloadUrl: 'https://evil.example.com/fake.apk',
            assetName: 'fake.apk',
          ),
          onProgress: (_) {},
        ),
        throwsA(
          isA<AppUpdateException>().having(
            (AppUpdateException e) => e.message,
            'message',
            equals(AppStrings.appUpdateInvalidDownloadError),
          ),
        ),
      );
    });

    test(
      'supports cancelling an active download and cleans up partial file',
      () async {
        final Completer<void> firstChunkSent = Completer<void>();
        final Completer<void> releaseServer = Completer<void>();
        final List<int> initialChunk = _fakeApkBytes(1024);

        requestHandler = (HttpRequest request) async {
          request.response.statusCode = HttpStatus.ok;
          request.response.contentLength = 1024 * 1024;
          request.response.add(initialChunk);
          await request.response.flush();
          if (!firstChunkSent.isCompleted) {
            firstChunkSent.complete();
          }
          await releaseServer.future;
          try {
            await request.response.close();
          } catch (_) {}
        };

        final GitHubAppUpdateService service = createService();
        final Future<String> downloadFuture = service.downloadUpdate(
          AppUpdateRelease(
            version: '1.2.0',
            tagName: 'v1.2.0',
            releaseName: 'v1.2.0',
            releaseNotes: '',
            downloadUrl: serverUri('/download/slow.apk').toString(),
            assetName: 'slow.apk',
          ),
          onProgress: (_) {},
        );

        await firstChunkSent.future;
        service.cancelDownload();
        releaseServer.complete();

        await expectLater(
          downloadFuture,
          throwsA(isA<AppUpdateCancelledException>()),
        );

        final Directory updatesDir = Directory(
          p.join(tempDir.path, SecurityConfig.appUpdateCacheDirectoryName),
        );
        expect(updatesDir.listSync(), isEmpty);
      },
    );
  });
}
