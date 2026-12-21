import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';

class DatabaseSeeder {
  final AppSettingRepository appSettingRepository;

  DatabaseSeeder({required this.appSettingRepository});

  Future<void>? _seedingFuture;

  Future<void> seed() {
    return _seedingFuture ??= _seedPin().whenComplete(() {
      _seedingFuture = null;
    });
  }

  Future<void> _seedPin() async {
    final bool hasPin = await appSettingRepository.hasPin();

    if (!hasPin) {
      await appSettingRepository.setPin(SecurityConfig.defaultPin);
    }
  }
}
