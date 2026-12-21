import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class NoteMedia extends Equatable {
  final String id;
  final String? noteId;
  final String fileName;
  final String mimeType;
  final int? width;
  final int? height;
  final int byteSize;
  final DateTime createdAt;

  const NoteMedia({
    required this.id,
    this.noteId,
    required this.fileName,
    required this.mimeType,
    this.width,
    this.height,
    required this.byteSize,
    required this.createdAt,
  });

  @override
  List<Object?> get props => <Object?>[
    id,
    noteId,
    fileName,
    mimeType,
    width,
    height,
    byteSize,
    createdAt,
  ];
}

class NoteMediaBackupEntry extends Equatable {
  final String id;
  final String? noteId;
  final String mimeType;
  final int? width;
  final int? height;
  final Uint8List bytes;
  final DateTime createdAt;

  const NoteMediaBackupEntry({
    required this.id,
    this.noteId,
    required this.mimeType,
    this.width,
    this.height,
    required this.bytes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => <Object?>[
    id,
    noteId,
    mimeType,
    width,
    height,
    bytes,
    createdAt,
  ];
}

sealed class NoteMediaException implements Exception {
  final String message;

  const NoteMediaException(this.message);

  @override
  String toString() => message;
}

final class InvalidNoteImageException extends NoteMediaException {
  const InvalidNoteImageException(super.message);
}

final class NoteImageTooLargeException extends NoteMediaException {
  const NoteImageTooLargeException(super.message);
}

final class NoteMediaStorageException extends NoteMediaException {
  const NoteMediaStorageException(super.message);
}

abstract class NoteMediaRepository {
  int get cacheGeneration;

  Future<NoteMedia> saveImage({required Uint8List bytes, String? noteId});

  Future<Uint8List?> loadImageBytes(String mediaId);

  Future<void> syncNoteMedia({
    required String noteId,
    required Set<String> referencedMediaIds,
  });

  Future<void> deleteMediaForNotes(List<String> noteIds);

  Future<void> cleanupUnreferencedMedia({
    Set<String> keepMediaIds = const <String>{},
  });

  Future<List<NoteMediaBackupEntry>> exportMediaByIds(Set<String> mediaIds);

  Future<void> replaceAllMedia(List<NoteMediaBackupEntry> entries);
}
