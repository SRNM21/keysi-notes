import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/features/vault/domain/entities/vault_attempt_record.dart';

class AppSettingRepositoryImpl implements AppSettingRepository {
  final AppSettingsDao _appSettingsDao;
  final PinHasher _pinHasher;
  String? _cachedPinHash;
  VaultAttemptRecord? _cachedAttemptRecord;
  String? _cachedTimeZone;
  bool _hasLoadedTimeZone = false;
  AppThemeMode? _cachedThemeMode;
  int _attemptCacheVersion = 0;

  AppSettingRepositoryImpl(this._appSettingsDao, this._pinHasher);

  Future<String?> _readStoredHash() async {
    _cachedPinHash ??= await _appSettingsDao.getValue(
      SecurityConfig.pinStorageKey,
    );
    return _cachedPinHash;
  }

  @override
  Future<bool> hasPin() async {
    final String? storedHash = await _readStoredHash();
    return storedHash != null && storedHash.isNotEmpty;
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final String? storedHash = await _readStoredHash();

    if (storedHash == null || storedHash.isEmpty) {
      return false;
    }

    final bool isValid = await _pinHasher.verify(
      pin: pin,
      storedHash: storedHash,
    );

    if (isValid && _pinHasher.needsRehash(storedHash)) {
      await setPin(pin);
    }

    return isValid;
  }

  @override
  Future<void> setPin(String pin) async {
    final String storedHash = await _pinHasher.hash(pin);
    _cachedPinHash = storedHash;

    await _appSettingsDao.setValue(
      key: SecurityConfig.pinStorageKey,
      value: storedHash,
    );
  }

  @override
  Future<void> deletePin() async {
    _cachedPinHash = null;
    await _appSettingsDao.deleteValue(SecurityConfig.pinStorageKey);
  }

  @override
  Future<void> warmCache() async {
    await Future.wait<Object?>(<Future<Object?>>[
      _readStoredHash(),
      getVaultAttemptRecord(),
    ]);
  }

  @override
  Future<VaultAttemptRecord> getVaultAttemptRecord() async {
    if (_cachedAttemptRecord != null) {
      return _cachedAttemptRecord!;
    }

    final int readVersion = _attemptCacheVersion;
    final String? raw = await _appSettingsDao.getValue(
      SecurityConfig.vaultAttemptsStorageKey,
    );
    final VaultAttemptRecord loaded = VaultAttemptRecord.fromJson(raw);

    if (_attemptCacheVersion == readVersion) {
      _cachedAttemptRecord = loaded;
    }

    return _cachedAttemptRecord ?? loaded;
  }

  @override
  Future<void> saveVaultAttemptRecord(VaultAttemptRecord record) async {
    _attemptCacheVersion++;
    _cachedAttemptRecord = record;

    if (record.isEmpty) {
      await _appSettingsDao.deleteValue(SecurityConfig.vaultAttemptsStorageKey);
      return;
    }

    await _appSettingsDao.setValue(
      key: SecurityConfig.vaultAttemptsStorageKey,
      value: record.toJson(),
    );
  }

  @override
  Future<void> clearVaultAttemptRecord() async {
    _attemptCacheVersion++;
    _cachedAttemptRecord = VaultAttemptRecord.empty;
    await _appSettingsDao.deleteValue(SecurityConfig.vaultAttemptsStorageKey);
  }

  @override
  Future<String?> getTimeZone() async {
    if (_hasLoadedTimeZone) {
      return _cachedTimeZone;
    }

    final String? stored = await _appSettingsDao.getValue(
      SecurityConfig.timeZoneStorageKey,
    );
    _cachedTimeZone = stored != null && stored.isNotEmpty ? stored : null;
    _hasLoadedTimeZone = true;
    return _cachedTimeZone;
  }

  @override
  Future<void> setTimeZone(String? timeZone) async {
    final String? normalized = timeZone?.trim();
    if (normalized == null || normalized.isEmpty) {
      _cachedTimeZone = null;
      _hasLoadedTimeZone = true;
      await _appSettingsDao.deleteValue(SecurityConfig.timeZoneStorageKey);
      return;
    }

    _cachedTimeZone = normalized;
    _hasLoadedTimeZone = true;
    await _appSettingsDao.setValue(
      key: SecurityConfig.timeZoneStorageKey,
      value: normalized,
    );
  }

  @override
  Future<AppThemeMode> getThemeMode() async {
    if (_cachedThemeMode != null) {
      return _cachedThemeMode!;
    }

    final String? stored = await _appSettingsDao.getValue(
      SecurityConfig.themeModeStorageKey,
    );
    _cachedThemeMode = AppThemeMode.fromStorageValue(stored);
    return _cachedThemeMode!;
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {
    _cachedThemeMode = mode;
    await _appSettingsDao.setValue(
      key: SecurityConfig.themeModeStorageKey,
      value: mode.name,
    );
  }

  @override
  Future<void> invalidateCache() async {
    _cachedPinHash = null;
    _cachedAttemptRecord = null;
    _cachedTimeZone = null;
    _hasLoadedTimeZone = false;
    _cachedThemeMode = null;
    _attemptCacheVersion++;
  }
}
