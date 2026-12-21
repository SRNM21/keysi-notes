import 'dart:typed_data';

import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';

class InspectedImage {
  final String mimeType;
  final int? width;
  final int? height;

  const InspectedImage({required this.mimeType, this.width, this.height});
}

class ImageFormatUtils {
  const ImageFormatUtils._();

  static const List<int> _pngMagic = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ];
  static const List<int> _jpegMagic = <int>[0xFF, 0xD8, 0xFF];
  static const List<int> _gif87Magic = <int>[
    0x47,
    0x49,
    0x46,
    0x38,
    0x37,
    0x61,
  ];
  static const List<int> _gif89Magic = <int>[
    0x47,
    0x49,
    0x46,
    0x38,
    0x39,
    0x61,
  ];
  static const List<int> _riffMagic = <int>[0x52, 0x49, 0x46, 0x46];
  static const List<int> _webpMagic = <int>[0x57, 0x45, 0x42, 0x50];
  static const List<int> _vp8Chunk = <int>[0x56, 0x50, 0x38, 0x20];
  static const List<int> _vp8lChunk = <int>[0x56, 0x50, 0x38, 0x4C];
  static const List<int> _vp8xChunk = <int>[0x56, 0x50, 0x38, 0x58];
  static const List<int> _bmpMagic = <int>[0x42, 0x4D];

  static InspectedImage inspect(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const InvalidNoteImageException(AppStrings.imageInvalidError);
    }
    if (bytes.length > AppDimensions.maxNoteImageBytes) {
      throw const NoteImageTooLargeException(AppStrings.imageTooLargeError);
    }

    if (_matchesAt(bytes, 0, _pngMagic)) {
      return _inspectPng(bytes);
    }
    if (_matchesAt(bytes, 0, _jpegMagic)) {
      return _inspectJpeg(bytes);
    }
    if (_matchesAt(bytes, 0, _gif87Magic) ||
        _matchesAt(bytes, 0, _gif89Magic)) {
      return _inspectGif(bytes);
    }
    if (bytes.length >= 12 &&
        _matchesAt(bytes, 0, _riffMagic) &&
        _matchesAt(bytes, 8, _webpMagic)) {
      return _inspectWebp(bytes);
    }
    if (_matchesAt(bytes, 0, _bmpMagic)) {
      return _inspectBmp(bytes);
    }

    throw const InvalidNoteImageException(AppStrings.imageInvalidError);
  }

  static InspectedImage _inspectPng(Uint8List bytes) {
    if (bytes.length < 24) {
      return const InspectedImage(mimeType: AppStrings.mimeTypePng);
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int width = data.getUint32(16);
    final int height = data.getUint32(20);
    return InspectedImage(
      mimeType: AppStrings.mimeTypePng,
      width: width > 0 ? width : null,
      height: height > 0 ? height : null,
    );
  }

  static InspectedImage _inspectJpeg(Uint8List bytes) {
    int offset = 2;
    while (offset + 1 < bytes.length) {
      while (offset < bytes.length && bytes[offset] != 0xFF) {
        offset++;
      }
      while (offset < bytes.length && bytes[offset] == 0xFF) {
        offset++;
      }
      if (offset >= bytes.length) {
        break;
      }

      final int marker = bytes[offset];
      offset++;

      if (marker == 0xD9 || marker == 0xDA) {
        break;
      }
      if (marker == 0x00 ||
          marker == 0x01 ||
          (marker >= 0xD0 && marker <= 0xD8)) {
        continue;
      }
      if (offset + 2 > bytes.length) {
        break;
      }

      final int segmentLength = (bytes[offset] << 8) | bytes[offset + 1];
      if (segmentLength < 2 || offset + segmentLength > bytes.length) {
        break;
      }

      if (_isJpegSofMarker(marker) && segmentLength >= 7) {
        final int height = (bytes[offset + 3] << 8) | bytes[offset + 4];
        final int width = (bytes[offset + 5] << 8) | bytes[offset + 6];
        return InspectedImage(
          mimeType: AppStrings.mimeTypeJpeg,
          width: width > 0 ? width : null,
          height: height > 0 ? height : null,
        );
      }

      offset += segmentLength;
    }

    return const InspectedImage(mimeType: AppStrings.mimeTypeJpeg);
  }

  static bool _isJpegSofMarker(int marker) {
    return (marker >= 0xC0 && marker <= 0xC3) ||
        (marker >= 0xC5 && marker <= 0xC7) ||
        (marker >= 0xC9 && marker <= 0xCB) ||
        (marker >= 0xCD && marker <= 0xCF);
  }

  static InspectedImage _inspectGif(Uint8List bytes) {
    if (bytes.length < 10) {
      return const InspectedImage(mimeType: AppStrings.mimeTypeGif);
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int width = data.getUint16(6, Endian.little);
    final int height = data.getUint16(8, Endian.little);
    return InspectedImage(
      mimeType: AppStrings.mimeTypeGif,
      width: width > 0 ? width : null,
      height: height > 0 ? height : null,
    );
  }

  static InspectedImage _inspectWebp(Uint8List bytes) {
    if (bytes.length < 16) {
      return const InspectedImage(mimeType: AppStrings.mimeTypeWebp);
    }

    final ByteData data = ByteData.sublistView(bytes);
    if (_matchesAt(bytes, 12, _vp8xChunk) && bytes.length >= 30) {
      final int width = 1 + (bytes[24] | (bytes[25] << 8) | (bytes[26] << 16));
      final int height = 1 + (bytes[27] | (bytes[28] << 8) | (bytes[29] << 16));
      return InspectedImage(
        mimeType: AppStrings.mimeTypeWebp,
        width: width > 0 ? width : null,
        height: height > 0 ? height : null,
      );
    }

    if (_matchesAt(bytes, 12, _vp8lChunk) &&
        bytes.length >= 25 &&
        bytes[20] == 0x2F) {
      final int bits = data.getUint32(21, Endian.little);
      final int width = (bits & 0x3FFF) + 1;
      final int height = ((bits >> 14) & 0x3FFF) + 1;
      return InspectedImage(
        mimeType: AppStrings.mimeTypeWebp,
        width: width > 0 ? width : null,
        height: height > 0 ? height : null,
      );
    }

    if (_matchesAt(bytes, 12, _vp8Chunk) &&
        bytes.length >= 30 &&
        bytes[23] == 0x9D &&
        bytes[24] == 0x01 &&
        bytes[25] == 0x2A) {
      final int width = data.getUint16(26, Endian.little) & 0x3FFF;
      final int height = data.getUint16(28, Endian.little) & 0x3FFF;
      return InspectedImage(
        mimeType: AppStrings.mimeTypeWebp,
        width: width > 0 ? width : null,
        height: height > 0 ? height : null,
      );
    }

    return const InspectedImage(mimeType: AppStrings.mimeTypeWebp);
  }

  static InspectedImage _inspectBmp(Uint8List bytes) {
    if (bytes.length < 26) {
      return const InspectedImage(mimeType: AppStrings.mimeTypeBmp);
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int width = data.getInt32(18, Endian.little).abs();
    final int height = data.getInt32(22, Endian.little).abs();
    return InspectedImage(
      mimeType: AppStrings.mimeTypeBmp,
      width: width > 0 ? width : null,
      height: height > 0 ? height : null,
    );
  }

  static bool _matchesAt(Uint8List bytes, int offset, List<int> pattern) {
    if (bytes.length < offset + pattern.length) {
      return false;
    }
    for (int i = 0; i < pattern.length; i++) {
      if (bytes[offset + i] != pattern[i]) {
        return false;
      }
    }
    return true;
  }
}
