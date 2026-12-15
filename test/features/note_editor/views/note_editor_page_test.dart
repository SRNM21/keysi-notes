import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/app_setting_dao.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/app_setting_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/database/seeder/database_seeder.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/note_editor/views/pages/note_editor_page.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';

void main() {
  group('NoteEditorPage rendering', () {
    late AppDatabase db;
    late NoteRepository noteRepository;
    late FolderRepository folderRepository;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final AppSettingsDao appSettingDao = AppSettingsDao(db);
      final NoteDao noteDao = NoteDao(db);
      final FolderDao folderDao = FolderDao(db);

      final AppSettingRepository appSettingRepository =
          AppSettingRepositoryImpl(appSettingDao, PinHasher());
      noteRepository = NoteRepositoryImpl(noteDao);
      folderRepository = FolderRepositoryImpl(folderDao, noteDao);

      final DatabaseSeeder seeder = DatabaseSeeder(
        appSettingRepository: appSettingRepository,
      );
      await seeder.seed();

      final String folderId = await folderRepository.addFolder('Personal');
      await noteRepository.addNote(
        'Public Test Note',
        'Sample public content',
        NoteType.text,
        folderId: folderId,
      );
      final String privateId = await noteRepository.addNote(
        'Private Test Note',
        'Sample private content',
        NoteType.text,
        folderId: folderId,
      );
      await noteRepository.hideNotes(<String>[privateId]);
    });

    tearDown(() async {
      await db.close();
    });

    Widget buildEditor({required NoteType type, String? noteId}) {
      return MultiRepositoryProvider(
        providers: <RepositoryProvider<dynamic>>[
          RepositoryProvider<NoteRepository>.value(value: noteRepository),
          RepositoryProvider<FolderRepository>.value(value: folderRepository),
        ],
        child: BlocProvider<FoldersBloc>(
          create: (_) => FoldersBloc(
            getFolders: GetFolders(folderRepository),
            addFolder: AddFolder(folderRepository),
            deleteFolders: DeleteFolders(folderRepository),
            updateFolder: UpdateFolder(folderRepository),
            pinFolders: PinFolders(folderRepository),
            getNoteCount: GetNoteCount(noteRepository),
          )..add(const LoadFolders()),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: NoteEditorPage(type: type, noteId: noteId),
          ),
        ),
      );
    }

    testWidgets('opens an existing note without border rendering exceptions', (
      WidgetTester tester,
    ) async {
      final List<Note> notes = await noteRepository.getPublicNotes();
      expect(notes, isNotEmpty);
      final Note existingNote = notes.first;

      await tester.pumpWidget(
        buildEditor(type: existingNote.type, noteId: existingNote.id),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(existingNote.title), findsOneWidget);
      expect(find.byTooltip(AppStrings.moveTooltip), findsOneWidget);
    });

    testWidgets(
      'hides move to folder button on header when opening a private note',
      (WidgetTester tester) async {
        final List<Note> privateNotes = await noteRepository.getPrivateNotes();
        expect(privateNotes, isNotEmpty);
        final Note privateNote = privateNotes.first;

        await tester.pumpWidget(
          buildEditor(type: privateNote.type, noteId: privateNote.id),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(privateNote.title), findsOneWidget);
        expect(find.text(AppStrings.vaultHeaderTitle), findsOneWidget);
        expect(find.byTooltip(AppStrings.moveTooltip), findsNothing);
      },
    );

    testWidgets('opens a new list note without border rendering exceptions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildEditor(type: NoteType.list));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
