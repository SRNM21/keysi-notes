import 'package:keysi_notes/core/config/security_config.dart';

class HexUtils {
  const HexUtils._();

  static String encode(List<int> bytes) {
    final StringBuffer buffer = StringBuffer();
    for (final int byte in bytes) {
      buffer.write(
        byte
            .toRadixString(SecurityConfig.hexRadix)
            .padLeft(SecurityConfig.hexBytePadWidth, SecurityConfig.hexPadChar),
      );
    }
    return buffer.toString();
  }

  static List<int> decode(String hex) {
    if (hex.length.isOdd) {
      throw const FormatException();
    }
    final int length = hex.length ~/ SecurityConfig.hexBytePadWidth;
    final List<int> bytes = List<int>.filled(length, 0);
    for (int i = 0; i < length; i++) {
      final int start = i * SecurityConfig.hexBytePadWidth;
      bytes[i] = int.parse(
        hex.substring(start, start + SecurityConfig.hexBytePadWidth),
        radix: SecurityConfig.hexRadix,
      );
    }
    return bytes;
  }
}
