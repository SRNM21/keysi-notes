import 'package:flutter/services.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/utils/runtime_environment.dart';
import 'package:package_info_plus/package_info_plus.dart';

typedef PackageInfoLoader = Future<PackageInfo> Function();

class PackageAppInfoService implements AppInfoService {
  final PackageInfoLoader? _customLoader;
  AppVersionInfo? _cached;
  Future<AppVersionInfo>? _inFlight;

  PackageAppInfoService({PackageInfoLoader? loader}) : _customLoader = loader;

  @override
  AppVersionInfo? get cachedVersionInfo => _cached;

  @override
  Future<AppVersionInfo> getVersionInfo() {
    if (_cached != null) {
      return Future<AppVersionInfo>.value(_cached!);
    }

    if (_customLoader == null && RuntimeEnvironment.isTest) {
      return Future<AppVersionInfo>.value(AppVersionInfo.empty);
    }

    return _inFlight ??= _load().whenComplete(() {
      _inFlight = null;
    });
  }

  Future<AppVersionInfo> _load() async {
    try {
      final PackageInfo info = await (_customLoader ?? PackageInfo.fromPlatform)
          .call();
      final AppVersionInfo resolved = AppVersionInfo(
        version: info.version.trim(),
        buildNumber: info.buildNumber.trim(),
      );
      if (!resolved.isEmpty) {
        _cached = resolved;
      }
      return resolved;
    } on MissingPluginException {
      return AppVersionInfo.empty;
    } on PlatformException {
      return AppVersionInfo.empty;
    } on UnsupportedError {
      return AppVersionInfo.empty;
    }
  }
}
