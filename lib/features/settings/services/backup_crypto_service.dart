import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';

class BackupCryptoService {
  final PinHasher _pinHasher;
  final int _iterations;

  BackupCryptoService({PinHasher? pinHasher, int? iterations})
    : _pinHasher = pinHasher ?? PinHasher(),
      _iterations = iterations ?? SecurityConfig.pbkdf2Iterations;

  bool get _isTestEnvironment =>
      !kIsWeb &&
      Platform.environment.containsKey(SecurityConfig.flutterTestEnvKey);

  Future<Uint8List> encrypt({
    required String plaintext,
    required String pin,
  }) async {
    if (!SecurityConfig.pinPattern.hasMatch(pin)) {
      throw const BackupInvalidPinException(AppStrings.invalidPinMessage);
    }

    final Random random = Random.secure();
    final List<int> salt = List<int>.generate(
      SecurityConfig.pbkdf2SaltLength,
      (_) => random.nextInt(SecurityConfig.byteMaxValue),
    );
    final List<int> nonce = List<int>.generate(
      SecurityConfig.backupNonceLength,
      (_) => random.nextInt(SecurityConfig.byteMaxValue),
    );

    final List<int> keyBytes = await _pinHasher.deriveKeyBytes(
      pin: pin,
      salt: salt,
      iterations: _iterations,
    );

    if (_isTestEnvironment) {
      return _encryptPayload(
        plaintext: plaintext,
        keyBytes: keyBytes,
        salt: salt,
        nonce: nonce,
        iterations: _iterations,
      );
    }

    return Isolate.run<Uint8List>(
      () => _encryptPayload(
        plaintext: plaintext,
        keyBytes: keyBytes,
        salt: salt,
        nonce: nonce,
        iterations: _iterations,
      ),
    );
  }

  static Future<Uint8List> _encryptPayload({
    required String plaintext,
    required List<int> keyBytes,
    required List<int> salt,
    required List<int> nonce,
    required int iterations,
  }) async {
    final AesGcm algorithm = AesGcm.with256bits();
    final SecretBox secretBox = await algorithm.encrypt(
      utf8.encode(plaintext),
      secretKey: SecretKey(keyBytes),
      nonce: nonce,
      aad: utf8.encode(SecurityConfig.backupAad),
    );

    final Map<String, Object> envelope = <String, Object>{
      SecurityConfig.backupEnvelopeFormatKey: SecurityConfig.backupFormatId,
      SecurityConfig.backupEnvelopeVersionKey:
          SecurityConfig.backupFormatVersion,
      SecurityConfig.backupEnvelopeAlgorithmKey:
          SecurityConfig.backupCipherAlgorithm,
      SecurityConfig.backupEnvelopeKdfKey: SecurityConfig.backupKdfAlgorithm,
      SecurityConfig.backupEnvelopeIterationsKey: iterations,
      SecurityConfig.backupEnvelopeSaltKey: base64Encode(salt),
      SecurityConfig.backupEnvelopeNonceKey: base64Encode(secretBox.nonce),
      SecurityConfig.backupEnvelopeCiphertextKey: base64Encode(
        secretBox.cipherText,
      ),
      SecurityConfig.backupEnvelopeMacKey: base64Encode(secretBox.mac.bytes),
    };

    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  void validateEnvelope(Uint8List bytes) {
    _parseEnvelope(bytes);
  }

  Future<String> decrypt({
    required Uint8List bytes,
    required String pin,
  }) async {
    final _ParsedBackupEnvelope envelope = _parseEnvelope(bytes);

    if (!SecurityConfig.pinPattern.hasMatch(pin)) {
      throw const BackupInvalidPinException(AppStrings.backupWrongPinError);
    }

    final List<int> keyBytes = await _pinHasher.deriveKeyBytes(
      pin: pin,
      salt: envelope.salt,
      iterations: envelope.iterations,
    );

    try {
      if (_isTestEnvironment) {
        return await _decryptPayload(
          cipherText: envelope.cipherText,
          nonce: envelope.nonce,
          mac: envelope.mac,
          keyBytes: keyBytes,
        );
      }

      return await Isolate.run<String>(
        () => _decryptPayload(
          cipherText: envelope.cipherText,
          nonce: envelope.nonce,
          mac: envelope.mac,
          keyBytes: keyBytes,
        ),
      );
    } on SecretBoxAuthenticationError {
      throw const BackupInvalidPinException(AppStrings.backupWrongPinError);
    } on FormatException {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
  }

  static Future<String> _decryptPayload({
    required List<int> cipherText,
    required List<int> nonce,
    required List<int> mac,
    required List<int> keyBytes,
  }) async {
    final AesGcm algorithm = AesGcm.with256bits();
    final List<int> clearBytes = await algorithm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
      secretKey: SecretKey(keyBytes),
      aad: utf8.encode(SecurityConfig.backupAad),
    );
    return utf8.decode(clearBytes);
  }

  _ParsedBackupEnvelope _parseEnvelope(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const BackupFormatException(AppStrings.backupEmptyFileError);
    }

    try {
      final Object? decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) {
        throw const BackupFormatException(AppStrings.backupInvalidFileError);
      }

      final Object? format = decoded[SecurityConfig.backupEnvelopeFormatKey];
      final Object? version = decoded[SecurityConfig.backupEnvelopeVersionKey];
      final Object? algorithm =
          decoded[SecurityConfig.backupEnvelopeAlgorithmKey];
      final Object? kdf = decoded[SecurityConfig.backupEnvelopeKdfKey];
      final Object? iterations =
          decoded[SecurityConfig.backupEnvelopeIterationsKey];

      if (format != SecurityConfig.backupFormatId ||
          version != SecurityConfig.backupFormatVersion ||
          algorithm != SecurityConfig.backupCipherAlgorithm ||
          kdf != SecurityConfig.backupKdfAlgorithm ||
          iterations is! int ||
          iterations < SecurityConfig.pbkdf2MinIterations ||
          iterations > SecurityConfig.pbkdf2MaxIterations) {
        throw const BackupFormatException(AppStrings.backupInvalidFileError);
      }

      final List<int> salt = _decodeBase64Field(
        decoded[SecurityConfig.backupEnvelopeSaltKey],
        expectedLength: SecurityConfig.pbkdf2SaltLength,
      );
      final List<int> nonce = _decodeBase64Field(
        decoded[SecurityConfig.backupEnvelopeNonceKey],
        expectedLength: SecurityConfig.backupNonceLength,
      );
      final List<int> cipherText = _decodeBase64Field(
        decoded[SecurityConfig.backupEnvelopeCiphertextKey],
      );
      final List<int> mac = _decodeBase64Field(
        decoded[SecurityConfig.backupEnvelopeMacKey],
        expectedLength: SecurityConfig.backupMacLength,
      );

      return _ParsedBackupEnvelope(
        iterations: iterations,
        salt: salt,
        nonce: nonce,
        cipherText: cipherText,
        mac: mac,
      );
    } on BackupException {
      rethrow;
    } on FormatException {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
  }

  List<int> _decodeBase64Field(Object? value, {int? expectedLength}) {
    if (value is! String || value.isEmpty) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }

    final List<int> decoded = base64Decode(value);
    if (expectedLength != null && decoded.length != expectedLength) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }

    return decoded;
  }
}

class _ParsedBackupEnvelope {
  final int iterations;
  final List<int> salt;
  final List<int> nonce;
  final List<int> cipherText;
  final List<int> mac;

  const _ParsedBackupEnvelope({
    required this.iterations,
    required this.salt,
    required this.nonce,
    required this.cipherText,
    required this.mac,
  });
}
