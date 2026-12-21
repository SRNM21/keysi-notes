import 'dart:collection';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/daos/note_media_dao.dart';
import 'package:keysi_notes/core/security/media_crypto_service.dart';
import 'package:keysi_notes/core/utils/image_format_utils.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class NoteMediaRepositoryImpl implements NoteMediaRepository {
  final NoteMediaDao _mediaDao;
  final NoteDao _noteDao;
  final MediaCryptoService _cryptoService;
  final Future<Directory> Function() _directoryProvider;
  final DateTime Function() _clock;
  final Uuid _uuid;

  final LinkedHashMap<String, Uint8List> _memoryCache =
      LinkedHashMap<String, Uint8List>();
  final Map<String, Future<Uint8List?>> _inFlightLoads =
      <String, Future<Uint8List?>>{};
  int _cachedBytesTotal = 0;
  int _cacheGeneration = 0;

  NoteMediaRepositoryImpl({
    required NoteMediaDao mediaDao,
    required NoteDao noteDao,
    MediaCryptoService? cryptoService,
    Future<Directory> Function()? directoryProvider,
    DateTime Function()? clock,
    Uuid? uuid,
  }) : _mediaDao = mediaDao,
       _noteDao = noteDao,
       _cryptoService = cryptoService ?? MediaCryptoService(),
       _directoryProvider = directoryProvider ?? _defaultDirectoryProvider,
       _clock = clock ?? DateTime.now,
       _uuid = uuid ?? const Uuid();

  @override
  int get cacheGeneration => _cacheGeneration;

  static Future<Directory> _defaultDirectoryProvider() async {
    final Directory docsDir = await getApplicationDocumentsDirectory();
    return Directory(
      p.join(docsDir.path, SecurityConfig.noteMediaDirectoryName),
    );
  }

  @override
  Future<NoteMedia> saveImage({
    required Uint8List bytes,
    String? noteId,
  }) async {
    final InspectedImage inspected = ImageFormatUtils.inspect(bytes);
    final String mediaId = _uuid.v4();
    final String fileName = '$mediaId${SecurityConfig.noteMediaFileExtension}';
    final DateTime now = _clock();

    final Uint8List encrypted = await _cryptoService.encrypt(
      plaintext: bytes,
      mediaId: mediaId,
    );

    final Directory dir = await _ensureMediaDirectory();
    final File writtenFile = await _writeEncryptedFile(
      dir: dir,
      fileName: fileName,
      encryptedBytes: encrypted,
    );

    try {
      await _mediaDao.insertMedia(
        NoteMediaTableCompanion.insert(
          id: mediaId,
          noteId: Value<String?>(noteId),
          fileName: fileName,
          mimeType: inspected.mimeType,
          width: Value<int?>(inspected.width),
          height: Value<int?>(inspected.height),
          byteSize: bytes.length,
          createdAt: now,
        ),
      );
    } catch (_) {
      await _deleteFileQuietly(writtenFile);
      throw const NoteMediaStorageException(AppStrings.imageInsertErrorMessage);
    }

    _putInCache(mediaId, bytes);

    return NoteMedia(
      id: mediaId,
      noteId: noteId,
      fileName: fileName,
      mimeType: inspected.mimeType,
      width: inspected.width,
      height: inspected.height,
      byteSize: bytes.length,
      createdAt: now,
    );
  }

  @override
  Future<Uint8List?> loadImageBytes(String mediaId) {
    final Uint8List? cached = _getFromCache(mediaId);
    if (cached != null) {
      return Future<Uint8List?>.value(cached);
    }

    final Future<Uint8List?>? pending = _inFlightLoads[mediaId];
    if (pending != null) {
      return pending;
    }

    late final Future<Uint8List?> future;
    future = _loadFromDisk(mediaId).whenComplete(() {
      if (identical(_inFlightLoads[mediaId], future)) {
        _inFlightLoads.remove(mediaId);
      }
    });
    _inFlightLoads[mediaId] = future;
    return future;
  }

  Future<Uint8List?> _loadFromDisk(String mediaId) async {
    final NoteMediaModel? model = await _mediaDao.getMediaById(mediaId);
    if (model == null) {
      return null;
    }

    final Directory dir = await _directoryProvider();
    final String safeName = p.basename(model.fileName);
    final File file = File(p.join(dir.path, safeName));
    if (!await file.exists()) {
      return null;
    }

    final Uint8List encrypted;
    try {
      encrypted = await file.readAsBytes();
    } catch (_) {
      return null;
    }

    final Uint8List? decrypted = await _cryptoService.decrypt(
      encryptedBlob: encrypted,
      mediaId: mediaId,
    );
    if (decrypted == null || decrypted.isEmpty) {
      return null;
    }

    _putInCache(mediaId, decrypted);
    return decrypted;
  }

  @override
  Future<void> syncNoteMedia({
    required String noteId,
    required Set<String> referencedMediaIds,
  }) async {
    final List<String> idList = referencedMediaIds.toList();
    await _mediaDao.attachedDatabase.transaction(() async {
      if (idList.isNotEmpty) {
        await _mediaDao.linkMediaToNote(noteId: noteId, mediaIds: idList);
      }
      await _mediaDao.unlinkMissingMediaForNote(
        noteId: noteId,
        keepMediaIds: idList,
      );
    });
  }

  @override
  Future<void> deleteMediaForNotes(List<String> noteIds) async {
    if (noteIds.isEmpty) {
      return;
    }

    final List<NoteMediaModel> rows = await _mediaDao.getMediaByNoteIds(
      noteIds,
    );
    if (rows.isEmpty) {
      return;
    }

    final Directory dir = await _directoryProvider();
    final List<String> mediaIds = <String>[];
    final List<Future<void>> deletions = <Future<void>>[];
    for (final NoteMediaModel row in rows) {
      mediaIds.add(row.id);
      _evictFromCache(row.id);
      deletions.add(
        _deleteFileQuietly(File(p.join(dir.path, p.basename(row.fileName)))),
      );
    }

    await Future.wait<void>(deletions);
    await _mediaDao.deleteMediaByIds(mediaIds);
    _cacheGeneration++;
  }

  @override
  Future<void> cleanupUnreferencedMedia({
    Set<String> keepMediaIds = const <String>{},
  }) async {
    final List<String> allNoteContents = await _noteDao.getAllNoteContents();
    final Set<String> referencedIds = Set<String>.from(keepMediaIds);

    for (final String content in allNoteContents) {
      referencedIds.addAll(NoteDocumentCodec.extractImageIds(content));
    }

    final List<NoteMediaModel> allMedia = await _mediaDao.getAllMedia();
    final Directory dir = await _directoryProvider();
    final List<String> orphanIds = <String>[];
    final Set<String> activeFileNames = <String>{};

    for (final NoteMediaModel row in allMedia) {
      final String safeName = p.basename(row.fileName);
      if (referencedIds.contains(row.id)) {
        activeFileNames.add(safeName);
      } else {
        orphanIds.add(row.id);
        _evictFromCache(row.id);
        await _deleteFileQuietly(File(p.join(dir.path, safeName)));
      }
    }

    if (orphanIds.isNotEmpty) {
      await _mediaDao.deleteMediaByIds(orphanIds);
      _cacheGeneration++;
    }

    if (await dir.exists()) {
      await for (final FileSystemEntity entity in dir.list()) {
        if (entity is! File) {
          continue;
        }
        final String name = p.basename(entity.path);
        if (name == SecurityConfig.noMediaFileName) {
          continue;
        }
        if (!activeFileNames.contains(name)) {
          await _deleteFileQuietly(entity);
        }
      }
    }
  }

  @override
  Future<List<NoteMediaBackupEntry>> exportMediaByIds(
    Set<String> mediaIds,
  ) async {
    if (mediaIds.isEmpty) {
      return const <NoteMediaBackupEntry>[];
    }

    final List<NoteMediaModel> rows = await _mediaDao.getMediaByIds(
      mediaIds.toList(),
    );
    final List<NoteMediaBackupEntry> entries = <NoteMediaBackupEntry>[];

    for (final NoteMediaModel row in rows) {
      final Uint8List? bytes = await loadImageBytes(row.id);
      if (bytes == null || bytes.isEmpty) {
        continue;
      }
      entries.add(
        NoteMediaBackupEntry(
          id: row.id,
          noteId: row.noteId,
          mimeType: row.mimeType,
          width: row.width,
          height: row.height,
          bytes: bytes,
          createdAt: row.createdAt,
        ),
      );
    }

    return entries;
  }

  @override
  Future<void> replaceAllMedia(List<NoteMediaBackupEntry> entries) async {
    _clearCache();
    _cacheGeneration++;

    final Directory dir = await _ensureMediaDirectory();
    final Set<String> preservedFileNames = <String>{};
    final List<NoteMediaTableCompanion> companions =
        <NoteMediaTableCompanion>[];

    for (final NoteMediaBackupEntry entry in entries) {
      final InspectedImage inspected = ImageFormatUtils.inspect(entry.bytes);
      final String fileName =
          '${entry.id}${SecurityConfig.noteMediaFileExtension}';
      final Uint8List encrypted = await _cryptoService.encrypt(
        plaintext: entry.bytes,
        mediaId: entry.id,
      );

      await _writeEncryptedFile(
        dir: dir,
        fileName: fileName,
        encryptedBytes: encrypted,
      );
      preservedFileNames.add(fileName);

      companions.add(
        NoteMediaTableCompanion.insert(
          id: entry.id,
          noteId: Value<String?>(entry.noteId),
          fileName: fileName,
          mimeType: inspected.mimeType,
          width: Value<int?>(entry.width ?? inspected.width),
          height: Value<int?>(entry.height ?? inspected.height),
          byteSize: entry.bytes.length,
          createdAt: entry.createdAt,
        ),
      );
    }

    await _mediaDao.attachedDatabase.transaction(() async {
      await _mediaDao.deleteAllMedia();
      if (companions.isNotEmpty) {
        await _mediaDao.attachedDatabase.batch((Batch batch) {
          batch.insertAll(
            _mediaDao.attachedDatabase.noteMediaTable,
            companions,
            mode: InsertMode.insertOrReplace,
          );
        });
      }
    });

    await for (final FileSystemEntity entity in dir.list()) {
      if (entity is! File) {
        continue;
      }
      final String name = p.basename(entity.path);
      if (name == SecurityConfig.noMediaFileName ||
          preservedFileNames.contains(name)) {
        continue;
      }
      await _deleteFileQuietly(entity);
    }
  }

  Future<Directory> _ensureMediaDirectory() async {
    final Directory dir = await _directoryProvider();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final File noMediaFile = File(
      p.join(dir.path, SecurityConfig.noMediaFileName),
    );
    if (!await noMediaFile.exists()) {
      await noMediaFile.create();
    }
    return dir;
  }

  Future<File> _writeEncryptedFile({
    required Directory dir,
    required String fileName,
    required Uint8List encryptedBytes,
  }) async {
    final String safeName = p.basename(fileName);
    final File target = File(p.join(dir.path, safeName));
    final File temp = File(
      p.join(dir.path, '$safeName${SecurityConfig.noteMediaTempExtension}'),
    );

    try {
      await temp.writeAsBytes(encryptedBytes, flush: true);
      if (await target.exists()) {
        await target.delete();
      }
      return await temp.rename(target.path);
    } catch (_) {
      await _deleteFileQuietly(temp);
      throw const NoteMediaStorageException(AppStrings.imageInsertErrorMessage);
    }
  }

  Future<void> _deleteFileQuietly(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Uint8List? _getFromCache(String mediaId) {
    final Uint8List? bytes = _memoryCache.remove(mediaId);
    if (bytes != null) {
      _memoryCache[mediaId] = bytes;
    }
    return bytes;
  }

  void _putInCache(String mediaId, Uint8List bytes) {
    if (bytes.length > AppDimensions.noteMediaMemoryCacheMaxBytes) {
      return;
    }

    _evictFromCache(mediaId);
    _memoryCache[mediaId] = bytes;
    _cachedBytesTotal += bytes.length;

    while (_memoryCache.length > AppDimensions.noteMediaMemoryCacheMaxEntries ||
        _cachedBytesTotal > AppDimensions.noteMediaMemoryCacheMaxBytes) {
      final String oldestKey = _memoryCache.keys.first;
      _evictFromCache(oldestKey);
    }
  }

  void _evictFromCache(String mediaId) {
    final Uint8List? removed = _memoryCache.remove(mediaId);
    if (removed != null) {
      _cachedBytesTotal -= removed.length;
    }
  }

  void _clearCache() {
    _memoryCache.clear();
    _cachedBytesTotal = 0;
  }
}
