import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:keysi_notes/core/config/app_strings.dart';

typedef NoteImageBytesLoader = Future<Uint8List?> Function(String mediaId);

class EncryptedNoteImageProvider
    extends ImageProvider<EncryptedNoteImageProvider> {
  final String mediaId;
  final int cacheGeneration;
  final NoteImageBytesLoader loader;

  const EncryptedNoteImageProvider({
    required this.mediaId,
    required this.cacheGeneration,
    required this.loader,
  });

  @override
  Future<EncryptedNoteImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return SynchronousFuture<EncryptedNoteImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    EncryptedNoteImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: 1,
      debugLabel: key.mediaId,
    );
  }

  Future<ui.Codec> _loadAsync(
    EncryptedNoteImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    final Uint8List? bytes = await loader(key.mediaId);
    if (bytes == null || bytes.isEmpty) {
      throw StateError(AppStrings.imageUnavailableLabel);
    }

    final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
      bytes,
    );
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is EncryptedNoteImageProvider &&
        other.mediaId == mediaId &&
        other.cacheGeneration == cacheGeneration;
  }

  @override
  int get hashCode => Object.hash(mediaId, cacheGeneration);
}
