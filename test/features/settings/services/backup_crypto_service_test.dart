import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/features/settings/services/backup_crypto_service.dart';

void main() {
  group('BackupCryptoService', () {
    late BackupCryptoService cryptoService;

    setUp(() {
      cryptoService = BackupCryptoService(
        iterations: SecurityConfig.pbkdf2MinIterations,
      );
    });

    test('encrypts and decrypts payload with matching PIN', () async {
      const String payload = '{"notes":[{"id":"1","title":"Secret"}]}';

      final Uint8List encrypted = await cryptoService.encrypt(
        plaintext: payload,
        pin: '2468',
      );

      expect(utf8.decode(encrypted), isNot(contains('Secret')));
      expect(() => cryptoService.validateEnvelope(encrypted), returnsNormally);

      final String decrypted = await cryptoService.decrypt(
        bytes: encrypted,
        pin: '2468',
      );
      expect(decrypted, equals(payload));
    });

    test('throws BackupInvalidPinException for wrong PIN', () async {
      final Uint8List encrypted = await cryptoService.encrypt(
        plaintext: '{"ok":true}',
        pin: '1234',
      );

      await expectLater(
        () => cryptoService.decrypt(bytes: encrypted, pin: '9999'),
        throwsA(isA<BackupInvalidPinException>()),
      );
    });

    test('rejects invalid, empty, or tampered backup envelopes', () async {
      expect(
        () => cryptoService.validateEnvelope(Uint8List(0)),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => cryptoService.validateEnvelope(
          Uint8List.fromList(utf8.encode('not json')),
        ),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => cryptoService.validateEnvelope(
          Uint8List.fromList(utf8.encode('{"format":"other","version":1}')),
        ),
        throwsA(isA<BackupFormatException>()),
      );

      final Uint8List encrypted = await cryptoService.encrypt(
        plaintext: '{"data":"important"}',
        pin: '0000',
      );
      final Map<String, dynamic> tampered =
          jsonDecode(utf8.decode(encrypted)) as Map<String, dynamic>;
      final List<int> cipherBytes = base64Decode(
        tampered[SecurityConfig.backupEnvelopeCiphertextKey] as String,
      );
      cipherBytes[0] ^= 0xFF;
      tampered[SecurityConfig.backupEnvelopeCiphertextKey] = base64Encode(
        cipherBytes,
      );

      final Uint8List tamperedBytes = Uint8List.fromList(
        utf8.encode(jsonEncode(tampered)),
      );
      await expectLater(
        () => cryptoService.decrypt(bytes: tamperedBytes, pin: '0000'),
        throwsA(isA<BackupInvalidPinException>()),
      );
    });
  });
}
