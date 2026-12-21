import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/security/media_crypto_service.dart';

void main() {
  group('MediaCryptoService', () {
    late MediaCryptoService cryptoService;
    final Uint8List samplePng = Uint8List.fromList(<int>[
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
    ]);

    setUp(() {
      cryptoService = MediaCryptoService(
        masterKeyProvider: () async => List<int>.generate(32, (int i) => i + 1),
      );
    });

    test(
      'encrypts image bytes into non-image KSM1 envelope and decrypts cleanly',
      () async {
        final Uint8List encryptedA = await cryptoService.encrypt(
          plaintext: samplePng,
          mediaId: 'media-1',
        );
        final Uint8List encryptedB = await cryptoService.encrypt(
          plaintext: samplePng,
          mediaId: 'media-1',
        );

        expect(
          encryptedA.sublist(0, SecurityConfig.mediaMagicBytes.length),
          SecurityConfig.mediaMagicBytes,
        );
        expect(encryptedA[4], SecurityConfig.mediaFormatVersion);
        expect(encryptedA, isNot(equals(encryptedB)));

        final Uint8List? decrypted = await cryptoService.decrypt(
          encryptedBlob: encryptedA,
          mediaId: 'media-1',
        );
        expect(decrypted, equals(samplePng));
      },
    );

    test(
      'rejects tampered ciphertext, mismatched mediaId, and invalid headers',
      () async {
        final Uint8List encrypted = await cryptoService.encrypt(
          plaintext: samplePng,
          mediaId: 'media-1',
        );

        final Uint8List wrongIdResult =
            await cryptoService.decrypt(
              encryptedBlob: encrypted,
              mediaId: 'media-2',
            ) ??
            Uint8List(0);
        expect(wrongIdResult, isEmpty);

        final Uint8List tampered = Uint8List.fromList(encrypted);
        tampered[tampered.length - 1] ^= 0xFF;
        expect(
          await cryptoService.decrypt(
            encryptedBlob: tampered,
            mediaId: 'media-1',
          ),
          isNull,
        );

        final Uint8List wrongMagic = Uint8List.fromList(encrypted);
        wrongMagic[0] = 0x00;
        expect(
          await cryptoService.decrypt(
            encryptedBlob: wrongMagic,
            mediaId: 'media-1',
          ),
          isNull,
        );
      },
    );
  });
}
