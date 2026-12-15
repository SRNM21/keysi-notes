import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/app_strings.dart';

class AppVersionInfo extends Equatable {
  final String version;
  final String buildNumber;

  const AppVersionInfo({required this.version, required this.buildNumber});

  static const AppVersionInfo empty = AppVersionInfo(
    version: '',
    buildNumber: '',
  );

  bool get isEmpty => version.isEmpty;

  String get shortLabel => AppStrings.appVersionShortLabel(version);

  String get fullLabel => AppStrings.appVersionFullLabel(version, buildNumber);

  @override
  List<Object?> get props => <Object?>[version, buildNumber];
}

abstract class AppInfoService {
  AppVersionInfo? get cachedVersionInfo;

  Future<AppVersionInfo> getVersionInfo();
}
