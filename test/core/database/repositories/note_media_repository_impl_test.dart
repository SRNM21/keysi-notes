import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/daos/note_media_dao.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_media_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/security/media_crypto_service.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:path/path.dart' as p;

void main() {
  group('NoteMediaRepositoryImpl', () {
    late AppDatabase db;
    late NoteDao noteDao;
    late NoteMediaDao mediaDao;
    late FolderDao folderDao;
    late Directory tempDir;
    late MediaCryptoService cryptoService;
    late NoteMediaRepositoryImpl mediaRepository;
    late NoteRepositoryImpl noteRepository;
    late FolderRepositoryImpl folderRepository;

    final Uint8List validPng = Uint8List.fromList(<int>[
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
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0A,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
    ]);

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      noteDao = NoteDao(db);
      mediaDao = NoteMediaDao(db);
      folderDao = FolderDao(db);
      tempDir = await Directory.systemTemp.createTemp('keysi_media_test_');
      cryptoService = MediaCryptoService(
        masterKeyProvider: () async =>
            List<int>.generate(32, (int i) => (i * 7) % 256),
      );
      mediaRepository = NoteMediaRepositoryImpl(
        mediaDao: mediaDao,
        noteDao: noteDao,
        cryptoService: cryptoService,
        directoryProvider: () async => tempDir,
      );
      noteRepository = NoteRepositoryImpl(
        noteDao,
        mediaRepository: mediaRepository,
      );
      folderRepository = FolderRepositoryImpl(
        folderDao,
        noteDao,
        mediaRepository: mediaRepository,
      );
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'stores image as encrypted non-image .ksmedia file with .nomedia and reloads from disk',
      () async {
        final NoteMedia saved = await mediaRepository.saveImage(
          bytes: validPng,
        );

        expect(
          saved.fileName.endsWith(SecurityConfig.noteMediaFileExtension),
          isTrue,
        );
        expect(saved.width, 1);
        expect(saved.height, 1);
        expect(saved.byteSize, validPng.length);

        final File noMediaFile = File(
          p.join(tempDir.path, SecurityConfig.noMediaFileName),
        );
        expect(await noMediaFile.exists(), isTrue);

        final File diskFile = File(p.join(tempDir.path, saved.fileName));
        expect(await diskFile.exists(), isTrue);

        final Uint8List rawDiskBytes = await diskFile.readAsBytes();
        expect(
          rawDiskBytes.sublist(0, SecurityConfig.mediaMagicBytes.length),
          SecurityConfig.mediaMagicBytes,
        );
        expect(rawDiskBytes, isNot(equals(validPng)));

        final NoteMediaRepositoryImpl coldRepo = NoteMediaRepositoryImpl(
          mediaDao: mediaDao,
          noteDao: noteDao,
          cryptoService: cryptoService,
          directoryProvider: () async => tempDir,
        );
        final Uint8List? loaded = await coldRepo.loadImageBytes(saved.id);
        expect(loaded, equals(validPng));
      },
    );

    test(
      'deletes encrypted disk files when deleting notes or folders with notes',
      () async {
        final String folderId = await folderRepository.addFolder('Photos');
        final NoteMedia mediaA = await mediaRepository.saveImage(
          bytes: validPng,
        );
        final NoteMedia mediaB = await mediaRepository.saveImage(
          bytes: validPng,
        );

        final String noteAId = await noteRepository.addNote(
          'Note A',
          NoteDocumentCodec.encode(
            NoteDocument(
              blocks: <NoteBlock>[
                NoteBlock(type: NoteBlockType.image, imageId: mediaA.id),
              ],
            ),
          ),
          folderId: folderId,
        );
        await mediaRepository.syncNoteMedia(
          noteId: noteAId,
          referencedMediaIds: <String>{mediaA.id},
        );

        final String noteBId = await noteRepository.addNote(
          'Note B',
          NoteDocumentCodec.encode(
            NoteDocument(
              blocks: <NoteBlock>[
                NoteBlock(type: NoteBlockType.image, imageId: mediaB.id),
              ],
            ),
          ),
          folderId: folderId,
        );
        await mediaRepository.syncNoteMedia(
          noteId: noteBId,
          referencedMediaIds: <String>{mediaB.id},
        );

        await noteRepository.deleteNotes(<String>[noteAId]);
        expect(
          await File(p.join(tempDir.path, mediaA.fileName)).exists(),
          isFalse,
        );
        expect(await mediaDao.getMediaById(mediaA.id), isNull);
        expect(
          await File(p.join(tempDir.path, mediaB.fileName)).exists(),
          isTrue,
        );

        await folderRepository.deleteFolders(<String>[
          folderId,
        ], deleteNotes: true);
        expect(
          await File(p.join(tempDir.path, mediaB.fileName)).exists(),
          isFalse,
        );
        expect(await mediaDao.getMediaById(mediaB.id), isNull);
      },
    );

    test(
      'cleanupUnreferencedMedia removes orphaned DB rows and stray files while keeping referenced media and .nomedia',
      () async {
        final NoteMedia kept = await mediaRepository.saveImage(bytes: validPng);
        final NoteMedia orphan = await mediaRepository.saveImage(
          bytes: validPng,
        );
        final File strayFile = File(p.join(tempDir.path, 'stray.ksmedia'));
        await strayFile.writeAsBytes(<int>[1, 2, 3, 4]);

        final String noteId = await noteRepository.addNote(
          'Kept Note',
          NoteDocumentCodec.encode(
            NoteDocument(
              blocks: <NoteBlock>[
                NoteBlock(type: NoteBlockType.image, imageId: kept.id),
              ],
            ),
          ),
        );
        await mediaRepository.syncNoteMedia(
          noteId: noteId,
          referencedMediaIds: <String>{kept.id},
        );

        await mediaRepository.cleanupUnreferencedMedia();

        expect(
          await File(p.join(tempDir.path, kept.fileName)).exists(),
          isTrue,
        );
        expect(await mediaDao.getMediaById(kept.id), isNotNull);
        expect(
          await File(p.join(tempDir.path, orphan.fileName)).exists(),
          isFalse,
        );
        expect(await mediaDao.getMediaById(orphan.id), isNull);
        expect(await strayFile.exists(), isFalse);
        expect(
          await File(
            p.join(tempDir.path, SecurityConfig.noMediaFileName),
          ).exists(),
          isTrue,
        );
      },
    );
  });
}
