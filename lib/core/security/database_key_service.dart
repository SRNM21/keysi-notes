import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:keysi_notes/core/config/security_config.dart';

class DatabaseKeyService {
  final FlutterSecureStorage _storage;

  DatabaseKeyService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<String> getOrCreateKeyHex() async {
    final String? storedKey = await _storage.read(
      key: SecurityConfig.databaseKeyStorageName,
    );

    if (storedKey != null) {
      _validateKey(storedKey);
      return storedKey;
    }

    final Random random = Random.secure();

    final String generatedKey =
        List<int>.generate(
              SecurityConfig.databaseKeyByteLength,
              (_) => random.nextInt(SecurityConfig.byteMaxValue),
            )
            .map(
              (int byte) => byte
                  .toRadixString(SecurityConfig.hexRadix)
                  .padLeft(
                    SecurityConfig.hexBytePadWidth,
                    SecurityConfig.hexPadChar,
                  ),
            )
            .join();

    await _storage.write(
      key: SecurityConfig.databaseKeyStorageName,
      value: generatedKey,
    );

    return generatedKey;
  }

  void _validateKey(String key) {
    if (!SecurityConfig.databaseKeyHexPattern.hasMatch(key)) {
      throw StateError(SecurityConfig.invalidDatabaseKeyError);
    }
  }
}
