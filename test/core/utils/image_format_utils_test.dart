import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/utils/image_format_utils.dart';

void main() {
  group('ImageFormatUtils', () {
    test('detects PNG header and extracts width and height', () {
      final Uint8List png = Uint8List.fromList(<int>[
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
        0x01,
        0x40,
        0x00,
        0x00,
        0x00,
        0xF0,
      ]);

      final InspectedImage inspected = ImageFormatUtils.inspect(png);
      expect(inspected.mimeType, AppStrings.mimeTypePng);
      expect(inspected.width, 320);
      expect(inspected.height, 240);
    });

    test('detects JPEG header and extracts SOF0 width and height', () {
      final Uint8List jpeg = Uint8List.fromList(<int>[
        0xFF,
        0xD8,
        0xFF,
        0xE0,
        0x00,
        0x04,
        0x00,
        0x00,
        0xFF,
        0xC0,
        0x00,
        0x0B,
        0x08,
        0x01,
        0xE0,
        0x02,
        0x80,
        0x03,
        0x00,
        0x00,
        0x00,
        0xFF,
        0xD9,
      ]);

      final InspectedImage inspected = ImageFormatUtils.inspect(jpeg);
      expect(inspected.mimeType, AppStrings.mimeTypeJpeg);
      expect(inspected.width, 640);
      expect(inspected.height, 480);
    });

    test('detects GIF89a header and extracts dimensions', () {
      final Uint8List gif = Uint8List.fromList(<int>[
        0x47,
        0x49,
        0x46,
        0x38,
        0x39,
        0x61,
        0x64,
        0x00,
        0x32,
        0x00,
      ]);

      final InspectedImage inspected = ImageFormatUtils.inspect(gif);
      expect(inspected.mimeType, AppStrings.mimeTypeGif);
      expect(inspected.width, 100);
      expect(inspected.height, 50);
    });

    test('detects WebP VP8X header and extracts dimensions', () {
      final Uint8List webp = Uint8List(30);
      webp.setRange(0, 4, <int>[0x52, 0x49, 0x46, 0x46]);
      webp.setRange(8, 12, <int>[0x57, 0x45, 0x42, 0x50]);
      webp.setRange(12, 16, <int>[0x56, 0x50, 0x38, 0x58]);
      webp[24] = 0x1F;
      webp[25] = 0x03;
      webp[26] = 0x00;
      webp[27] = 0x57;
      webp[28] = 0x02;
      webp[29] = 0x00;

      final InspectedImage inspected = ImageFormatUtils.inspect(webp);
      expect(inspected.mimeType, AppStrings.mimeTypeWebp);
      expect(inspected.width, 800);
      expect(inspected.height, 600);
    });

    test('detects BMP header and extracts dimensions', () {
      final Uint8List bmp = Uint8List(26);
      bmp[0] = 0x42;
      bmp[1] = 0x4D;
      final ByteData view = ByteData.sublistView(bmp);
      view.setInt32(18, 128, Endian.little);
      view.setInt32(22, -64, Endian.little);

      final InspectedImage inspected = ImageFormatUtils.inspect(bmp);
      expect(inspected.mimeType, AppStrings.mimeTypeBmp);
      expect(inspected.width, 128);
      expect(inspected.height, 64);
    });

    test('throws InvalidNoteImageException for empty or non-image bytes', () {
      expect(
        () => ImageFormatUtils.inspect(Uint8List(0)),
        throwsA(isA<InvalidNoteImageException>()),
      );
      expect(
        () => ImageFormatUtils.inspect(
          Uint8List.fromList(<int>[0x48, 0x65, 0x6C, 0x6C, 0x6F]),
        ),
        throwsA(isA<InvalidNoteImageException>()),
      );
    });

    test('throws NoteImageTooLargeException when exceeding size limit', () {
      final Uint8List oversized = Uint8List(
        AppDimensions.maxNoteImageBytes + 1,
      );
      oversized[0] = 0x89;
      oversized[1] = 0x50;

      expect(
        () => ImageFormatUtils.inspect(oversized),
        throwsA(isA<NoteImageTooLargeException>()),
      );
    });
  });
}
