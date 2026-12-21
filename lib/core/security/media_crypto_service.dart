import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/security/database_key_service.dart';
import 'package:keysi_notes/core/utils/hex_utils.dart';
import 'package:keysi_notes/core/utils/runtime_environment.dart';

class MediaCryptoService {
  static final AesGcm _aesGcm = AesGcm.with256bits();
  static final Hkdf _hkdf = Hkdf(
    hmac: Hmac.sha256(),
    outputLength: SecurityConfig.mediaKeyByteLength,
  );
  static final List<int> _hkdfInfoBytes = utf8.encode(
    SecurityConfig.mediaKeyHkdfInfo,
  );

  final DatabaseKeyService? _databaseKeyService;
  final Future<List<int>> Function()? _masterKeyProvider;
  Future<List<int>>? _derivedKeyFuture;

  MediaCryptoService({
    DatabaseKeyService? databaseKeyService,
    Future<List<int>> Function()? masterKeyProvider,
  }) : _databaseKeyService = masterKeyProvider == null
           ? (databaseKeyService ?? DatabaseKeyService())
           : null,
       _masterKeyProvider = masterKeyProvider;

  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required String mediaId,
  }) async {
    final List<int> keyBytes = await _getDerivedKeyBytes();
    final Random random = Random.secure();
    final Uint8List nonce = Uint8List.fromList(
      List<int>.generate(
        SecurityConfig.mediaNonceLength,
        (_) => random.nextInt(SecurityConfig.byteMaxValue),
      ),
    );
    final List<int> aad = utf8.encode(
      '${SecurityConfig.mediaEncryptionAadPrefix}$mediaId',
    );

    if (RuntimeEnvironment.isTest) {
      return _encryptPayload(
        plaintext: plaintext,
        keyBytes: keyBytes,
        nonce: nonce,
        aad: aad,
      );
    }

    return Isolate.run<Uint8List>(
      () => _encryptPayload(
        plaintext: plaintext,
        keyBytes: keyBytes,
        nonce: nonce,
        aad: aad,
      ),
    );
  }

  Future<Uint8List?> decrypt({
    required Uint8List encryptedBlob,
    required String mediaId,
  }) async {
    if (encryptedBlob.length < SecurityConfig.mediaHeaderByteLength) {
      return null;
    }

    for (int i = 0; i < SecurityConfig.mediaMagicBytes.length; i++) {
      if (encryptedBlob[i] != SecurityConfig.mediaMagicBytes[i]) {
        return null;
      }
    }

    final int versionOffset = SecurityConfig.mediaMagicBytes.length;
    if (encryptedBlob[versionOffset] != SecurityConfig.mediaFormatVersion) {
      return null;
    }

    final int nonceStart = versionOffset + 1;
    final int macStart = nonceStart + SecurityConfig.mediaNonceLength;
    final int cipherStart = macStart + SecurityConfig.mediaMacLength;

    final Uint8List nonce = Uint8List.sublistView(
      encryptedBlob,
      nonceStart,
      macStart,
    );
    final Uint8List mac = Uint8List.sublistView(
      encryptedBlob,
      macStart,
      cipherStart,
    );
    final Uint8List cipherText = Uint8List.sublistView(
      encryptedBlob,
      cipherStart,
    );

    final List<int> keyBytes = await _getDerivedKeyBytes();
    final List<int> aad = utf8.encode(
      '${SecurityConfig.mediaEncryptionAadPrefix}$mediaId',
    );

    try {
      if (RuntimeEnvironment.isTest) {
        return await _decryptPayload(
          cipherText: cipherText,
          nonce: nonce,
          mac: mac,
          keyBytes: keyBytes,
          aad: aad,
        );
      }

      return await Isolate.run<Uint8List>(
        () => _decryptPayload(
          cipherText: cipherText,
          nonce: nonce,
          mac: mac,
          keyBytes: keyBytes,
          aad: aad,
        ),
      );
    } on SecretBoxAuthenticationError {
      return null;
    }
  }

  Future<List<int>> _getDerivedKeyBytes() {
    return _derivedKeyFuture ??= _deriveKeyBytes().catchError((Object error) {
      _derivedKeyFuture = null;
      throw error;
    });
  }

  Future<List<int>> _deriveKeyBytes() async {
    final List<int> masterKeyBytes = _masterKeyProvider != null
        ? await _masterKeyProvider()
        : HexUtils.decode(await _databaseKeyService!.getOrCreateKeyHex());

    final SecretKey derivedKey = await _hkdf.deriveKey(
      secretKey: SecretKey(masterKeyBytes),
      info: _hkdfInfoBytes,
    );
    return derivedKey.extractBytes();
  }

  static Future<Uint8List> _encryptPayload({
    required Uint8List plaintext,
    required List<int> keyBytes,
    required Uint8List nonce,
    required List<int> aad,
  }) async {
    final SecretBox secretBox = await _aesGcm.encrypt(
      plaintext,
      secretKey: SecretKey(keyBytes),
      nonce: nonce,
      aad: aad,
    );

    final Uint8List output = Uint8List(
      SecurityConfig.mediaHeaderByteLength + secretBox.cipherText.length,
    );
    int offset = 0;
    output.setRange(
      offset,
      offset + SecurityConfig.mediaMagicBytes.length,
      SecurityConfig.mediaMagicBytes,
    );
    offset += SecurityConfig.mediaMagicBytes.length;
    output[offset] = SecurityConfig.mediaFormatVersion;
    offset += 1;
    output.setRange(
      offset,
      offset + SecurityConfig.mediaNonceLength,
      secretBox.nonce,
    );
    offset += SecurityConfig.mediaNonceLength;
    output.setRange(
      offset,
      offset + SecurityConfig.mediaMacLength,
      secretBox.mac.bytes,
    );
    offset += SecurityConfig.mediaMacLength;
    output.setRange(offset, output.length, secretBox.cipherText);
    return output;
  }

  static Future<Uint8List> _decryptPayload({
    required Uint8List cipherText,
    required Uint8List nonce,
    required Uint8List mac,
    required List<int> keyBytes,
    required List<int> aad,
  }) async {
    final List<int> decrypted = await _aesGcm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
      secretKey: SecretKey(keyBytes),
      aad: aad,
    );
    return Uint8List.fromList(decrypted);
  }
}
