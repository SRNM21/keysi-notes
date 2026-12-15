import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/features/vault/domain/entities/vault_attempt_record.dart';

abstract interface class AppSettingRepository {
  Future<bool> hasPin();
  Future<bool> verifyPin(String pin);
  Future<void> setPin(String pin);
  Future<void> deletePin();
  Future<void> warmCache();
  Future<VaultAttemptRecord> getVaultAttemptRecord();
  Future<void> saveVaultAttemptRecord(VaultAttemptRecord record);
  Future<void> clearVaultAttemptRecord();
  Future<String?> getTimeZone();
  Future<void> setTimeZone(String? timeZone);
  Future<AppThemeMode> getThemeMode();
  Future<void> setThemeMode(AppThemeMode mode);
  Future<void> invalidateCache();
}
