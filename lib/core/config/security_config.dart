class SecurityConfig {
  const SecurityConfig._();

  static const String databaseFileName = 'notes.sqlite';
  static const int databaseSchemaVersion = 3;
  static const String sqliteCipherPragma = 'PRAGMA cipher;';
  static const String sqliteForeignKeysPragma = 'PRAGMA foreign_keys = ON;';
  static const String sqliteMasterCountQuery =
      'SELECT count(*) FROM sqlite_master;';
  static const String sqliteEncryptionUnavailableError =
      'SQLite encryption is unavailable. Verify the sqlite3mc build hook.';

  static String hexKeyPragma(String keyHex) => "PRAGMA hexkey = '$keyHex';";

  static const String databaseKeyStorageName = 'greg_doomshop_gengar_dev';
  static const int databaseKeyByteLength = 32;
  static const int byteMaxValue = 256;
  static const int hexRadix = 16;
  static const int hexBytePadWidth = 2;
  static const String hexPadChar = '0';
  static final RegExp databaseKeyHexPattern = RegExp(r'^[0-9a-fA-F]{64}$');
  static const String invalidDatabaseKeyError =
      'The stored database encryption key is invalid. '
      'Do not replace it automatically.';

  static const String pinStorageKey = 'GREG';
  static const String vaultAttemptsStorageKey = 'vault_pin_attempts';
  static const String vaultFailedAttemptsKey = 'failedAttempts';
  static const String vaultWindowStartedAtKey = 'windowStartedAt';
  static const String vaultLockoutEndsAtKey = 'lockoutEndsAt';
  static const String defaultPin = '0000';
  static const int pinLength = 4;
  static const int maxPinAttempts = 3;
  static const int pinLockoutDurationSeconds = 30;
  static const int pinAttemptResetHours = 24;
  static const String pinCryptoChannelName = 'com.greg.keysi_notes/pin_crypto';
  static const String pinCryptoPbkdf2Method = 'pbkdf2';
  static const String pinCryptoPasswordArg = 'password';
  static const String pinCryptoSaltArg = 'salt';
  static const String pinCryptoIterationsArg = 'iterations';
  static const String pinCryptoBitsArg = 'bits';
  static const String flutterTestEnvKey = 'FLUTTER_TEST';
  static const String pbkdf2AlgorithmId = 'pbkdf2-sha256';
  static const int pbkdf2Iterations = 100000;
  static const int pbkdf2MinIterations = 10000;
  static const int pbkdf2MaxIterations = 1000000;
  static const int pbkdf2SaltLength = 16;
  static const int pbkdf2HashLength = 32;
  static const int bitsPerByte = 8;
  static const int hashPartsCount = 4;
  static const String hashPartDelimiter = r'$';
  static final RegExp pinPattern = RegExp(r'^\d{4}$');
  static const String invalidPinFormatError =
      'PIN must contain exactly four digits.';

  static const String timeZoneStorageKey = 'app_timezone';
  static const String themeModeStorageKey = 'app_theme_mode';
  static const String defaultFallbackTimeZone = 'UTC';

  static const String backupFormatId = 'keysi_notes_backup';
  static const int backupFormatVersion = 1;
  static const String backupCipherAlgorithm = 'aes-256-gcm';
  static const String backupKdfAlgorithm = 'pbkdf2-hmac-sha256';
  static const String backupAad = 'keysi_notes_backup:v1';
  static const int backupNonceLength = 12;
  static const int backupMacLength = 16;
  static const String backupFilePrefix = 'keysi_notes_backup_';
  static const String backupFileExtension = '.ksbackup';
  static const String backupFileMimeType = 'application/octet-stream';

  static const String backupEnvelopeFormatKey = 'format';
  static const String backupEnvelopeVersionKey = 'version';
  static const String backupEnvelopeAlgorithmKey = 'algorithm';
  static const String backupEnvelopeKdfKey = 'kdf';
  static const String backupEnvelopeIterationsKey = 'iterations';
  static const String backupEnvelopeSaltKey = 'salt';
  static const String backupEnvelopeNonceKey = 'nonce';
  static const String backupEnvelopeCiphertextKey = 'ciphertext';
  static const String backupEnvelopeMacKey = 'mac';

  static const String backupPayloadExportedAtKey = 'exportedAt';
  static const String backupPayloadFoldersKey = 'folders';
  static const String backupPayloadNotesKey = 'notes';
  static const String backupPayloadRemindersKey = 'calendarReminders';
  static const String backupPayloadSettingsKey = 'settings';
  static const String backupPayloadPinHashKey = 'pinHash';
  static const String backupPayloadTimeZoneKey = 'timeZone';
  static const String backupPayloadThemeModeKey = 'themeMode';

  static const String backupFieldIdKey = 'id';
  static const String backupFieldNameKey = 'name';
  static const String backupFieldFolderIdKey = 'folderId';
  static const String backupFieldTitleKey = 'title';
  static const String backupFieldContentKey = 'content';
  static const String backupFieldTypeKey = 'type';
  static const String backupFieldIsPinnedKey = 'isPinned';
  static const String backupFieldIsPrivateKey = 'isPrivate';
  static const String backupFieldIsAllDayKey = 'isAllDay';
  static const String backupFieldStartDateTimeKey = 'startDateTime';
  static const String backupFieldEndDateTimeKey = 'endDateTime';
  static const String backupFieldRepeatKey = 'repeat';
  static const String backupFieldAlertValueKey = 'alertValue';
  static const String backupFieldAlertUnitKey = 'alertUnit';
  static const String backupFieldAlertIsCustomKey = 'alertIsCustom';
  static const String backupFieldIsReminderEnabledKey = 'isReminderEnabled';
  static const String backupFieldIsCompletedKey = 'isCompleted';
  static const String backupFieldCreatedAtKey = 'createdAt';
  static const String backupFieldUpdatedAtKey = 'updatedAt';
}
