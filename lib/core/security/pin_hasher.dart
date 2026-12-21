import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/utils/runtime_environment.dart';

class PinHasher {
  static const MethodChannel _channel = MethodChannel(
    SecurityConfig.pinCryptoChannelName,
  );

  final int _defaultIterations;

  PinHasher({int defaultIterations = SecurityConfig.pbkdf2Iterations})
    : _defaultIterations = defaultIterations;

  Future<String> hash(String pin, {int? iterations}) async {
    _validatePin(pin);

    final int targetIterations = iterations ?? _defaultIterations;
    final Random random = Random.secure();
    final List<int> salt = List<int>.generate(
      SecurityConfig.pbkdf2SaltLength,
      (_) => random.nextInt(SecurityConfig.byteMaxValue),
    );

    final List<int> hashBytes = await deriveKeyBytes(
      pin: pin,
      salt: salt,
      iterations: targetIterations,
    );

    return <String>[
      SecurityConfig.pbkdf2AlgorithmId,
      '$targetIterations',
      base64Encode(salt),
      base64Encode(hashBytes),
    ].join(SecurityConfig.hashPartDelimiter);
  }

  bool needsRehash(String storedHash) {
    final List<String> parts = storedHash.split(
      SecurityConfig.hashPartDelimiter,
    );
    if (parts.length != SecurityConfig.hashPartsCount ||
        parts[0] != SecurityConfig.pbkdf2AlgorithmId) {
      return false;
    }

    final int? iterations = int.tryParse(parts[1]);
    return iterations != null && iterations != _defaultIterations;
  }

  Future<bool> verify({required String pin, required String storedHash}) async {
    if (!SecurityConfig.pinPattern.hasMatch(pin)) {
      return false;
    }

    try {
      final List<String> parts = storedHash.split(
        SecurityConfig.hashPartDelimiter,
      );

      if (parts.length != SecurityConfig.hashPartsCount ||
          parts[0] != SecurityConfig.pbkdf2AlgorithmId) {
        return false;
      }

      final int? iterations = int.tryParse(parts[1]);
      if (iterations == null ||
          iterations < SecurityConfig.pbkdf2MinIterations ||
          iterations > SecurityConfig.pbkdf2MaxIterations) {
        return false;
      }

      final List<int> salt = base64Decode(parts[2]);
      final List<int> expectedHash = base64Decode(parts[3]);

      if (salt.length != SecurityConfig.pbkdf2SaltLength ||
          expectedHash.length != SecurityConfig.pbkdf2HashLength) {
        return false;
      }

      final List<int> actualHash = await deriveKeyBytes(
        pin: pin,
        salt: salt,
        iterations: iterations,
      );

      int difference = 0;

      for (int i = 0; i < SecurityConfig.pbkdf2HashLength; i++) {
        difference |= actualHash[i] ^ expectedHash[i];
      }

      return difference == 0;
    } on FormatException {
      return false;
    }
  }

  Future<List<int>> deriveKeyBytes({
    required String pin,
    required List<int> salt,
    int? iterations,
  }) async {
    final int targetIterations = iterations ?? _defaultIterations;
    final int bits =
        SecurityConfig.pbkdf2HashLength * SecurityConfig.bitsPerByte;

    if (RuntimeEnvironment.isTest) {
      return _deriveInDart(
        pin: pin,
        salt: salt,
        iterations: targetIterations,
        bits: bits,
      );
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final List<int>? nativeBytes = await _tryDeriveNative(
        pin: pin,
        salt: salt,
        iterations: targetIterations,
        bits: bits,
      );
      if (nativeBytes != null) {
        return nativeBytes;
      }
    }

    return Isolate.run<List<int>>(
      () => _deriveInDart(
        pin: pin,
        salt: salt,
        iterations: targetIterations,
        bits: bits,
      ),
    );
  }

  Future<List<int>?> _tryDeriveNative({
    required String pin,
    required List<int> salt,
    required int iterations,
    required int bits,
  }) async {
    try {
      final Uint8List? nativeBytes = await _channel.invokeMethod<Uint8List>(
        SecurityConfig.pinCryptoPbkdf2Method,
        <String, Object>{
          SecurityConfig.pinCryptoPasswordArg: pin,
          SecurityConfig.pinCryptoSaltArg: Uint8List.fromList(salt),
          SecurityConfig.pinCryptoIterationsArg: iterations,
          SecurityConfig.pinCryptoBitsArg: bits,
        },
      );
      if (nativeBytes != null &&
          nativeBytes.length == SecurityConfig.pbkdf2HashLength) {
        return nativeBytes;
      }
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FlutterError {
      return null;
    }
  }

  static Future<List<int>> _deriveInDart({
    required String pin,
    required List<int> salt,
    required int iterations,
    required int bits,
  }) async {
    final DartPbkdf2 algorithm = DartPbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: bits,
    );
    final SecretKey derivedKey = await algorithm.deriveKeyFromPassword(
      password: pin,
      nonce: salt,
    );
    return derivedKey.extractBytes();
  }

  void _validatePin(String pin) {
    if (!SecurityConfig.pinPattern.hasMatch(pin)) {
      throw ArgumentError(SecurityConfig.invalidPinFormatError);
    }
  }
}
