import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';

abstract class AppUpdateInstaller {
  Future<List<String>> getSupportedAbis();

  Future<bool> canRequestPackageInstalls();

  Future<AppUpdateInstallOutcome> installApk({
    required String filePath,
    required String targetVersion,
  });
}

class MethodChannelAppUpdateInstaller implements AppUpdateInstaller {
  final MethodChannel _channel;
  final bool Function() _isAndroidPlatform;

  MethodChannelAppUpdateInstaller({
    MethodChannel? channel,
    bool Function()? isAndroidPlatform,
  }) : _channel =
           channel ?? const MethodChannel(SecurityConfig.appUpdateChannelName),
       _isAndroidPlatform = isAndroidPlatform ?? _defaultIsAndroid;

  static bool _defaultIsAndroid() => !kIsWeb && Platform.isAndroid;

  @override
  Future<List<String>> getSupportedAbis() async {
    if (!_isAndroidPlatform()) {
      return const <String>[];
    }

    try {
      final List<Object?>? rawAbis = await _channel.invokeMethod<List<Object?>>(
        SecurityConfig.appUpdateMethodGetSupportedAbis,
      );
      if (rawAbis == null) {
        return const <String>[];
      }
      return rawAbis
          .whereType<String>()
          .map((String abi) => abi.trim())
          .where((String abi) => abi.isNotEmpty)
          .toList();
    } on MissingPluginException {
      return const <String>[];
    } on PlatformException {
      return const <String>[];
    }
  }

  @override
  Future<bool> canRequestPackageInstalls() async {
    if (!_isAndroidPlatform()) {
      return false;
    }

    try {
      final bool? allowed = await _channel.invokeMethod<bool>(
        SecurityConfig.appUpdateMethodCanRequestPackageInstalls,
      );
      return allowed ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<AppUpdateInstallOutcome> installApk({
    required String filePath,
    required String targetVersion,
  }) async {
    if (!_isAndroidPlatform()) {
      return AppUpdateInstallOutcome.unsupportedPlatform;
    }

    try {
      final String? outcome = await _channel.invokeMethod<String>(
        SecurityConfig.appUpdateMethodInstallApk,
        <String, Object>{
          SecurityConfig.appUpdateArgFilePath: filePath,
          SecurityConfig.appUpdateArgTargetVersion: targetVersion,
        },
      );

      if (outcome == SecurityConfig.appUpdateOutcomePermissionRequired) {
        return AppUpdateInstallOutcome.permissionRequired;
      }
      if (outcome == SecurityConfig.appUpdateOutcomeInstallerLaunched) {
        return AppUpdateInstallOutcome.installerLaunched;
      }
      throw const AppUpdateException(AppStrings.appUpdateInstallFailedError);
    } on MissingPluginException {
      return AppUpdateInstallOutcome.unsupportedPlatform;
    } on PlatformException catch (error) {
      throw AppUpdateException(
        error.message?.trim().isNotEmpty == true
            ? error.message!.trim()
            : AppStrings.appUpdateInstallFailedError,
      );
    }
  }
}
