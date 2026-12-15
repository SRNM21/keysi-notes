import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/folders/views/pages/folders_page.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note_count.dart';

void main() {
  group('Duplicate Folder Name Prevention', () {
    late AppDatabase db;
    late FolderRepository folderRepository;
    late NoteRepository noteRepository;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final FolderDao folderDao = FolderDao(db);
      final NoteDao noteDao = NoteDao(db);
      folderRepository = FolderRepositoryImpl(folderDao, noteDao);
      noteRepository = NoteRepositoryImpl(noteDao);
    });

    tearDown(() async {
      await db.close();
    });

    FoldersBloc createFoldersBloc() {
      return FoldersBloc(
        getFolders: GetFolders(folderRepository),
        addFolder: AddFolder(folderRepository),
        deleteFolders: DeleteFolders(folderRepository),
        updateFolder: UpdateFolder(folderRepository),
        pinFolders: PinFolders(folderRepository),
        getNoteCount: GetNoteCount(noteRepository),
      );
    }

    test(
      'FolderRepositoryImpl rejects duplicate names on add and update while allowing self-rename',
      () async {
        final String workId = await folderRepository.addFolder('  Work  ');
        await folderRepository.addFolder('Personal');

        await expectLater(
          folderRepository.addFolder('Work'),
          throwsA(isA<DuplicateFolderNameException>()),
        );
        await expectLater(
          folderRepository.addFolder('  work  '),
          throwsA(isA<DuplicateFolderNameException>()),
        );
        await expectLater(
          folderRepository.addFolder('All'),
          throwsA(isA<DuplicateFolderNameException>()),
        );

        final Folder work = (await folderRepository.getFolderById(workId))!;
        expect(work.name, 'Work');

        await expectLater(
          folderRepository.updateFolder(work.copyWith(name: 'personal')),
          throwsA(isA<DuplicateFolderNameException>()),
        );
        await expectLater(
          folderRepository.updateFolder(work.copyWith(name: 'all')),
          throwsA(isA<DuplicateFolderNameException>()),
        );

        await folderRepository.updateFolder(work.copyWith(name: '  WORK  '));
        final Folder updated = (await folderRepository.getFolderById(workId))!;
        expect(updated.name, 'WORK');
      },
    );

    test(
      'FoldersBloc ignores duplicate AddFolderEvent and EditFolderEvent without losing loaded state',
      () async {
        await folderRepository.addFolder('Work');
        await folderRepository.addFolder('Personal');

        final FoldersBloc bloc = createFoldersBloc();
        addTearDown(bloc.close);

        bloc.add(const LoadFolders());
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(bloc.state, isA<FoldersLoaded>());
        final FoldersLoaded initial = bloc.state as FoldersLoaded;
        expect(initial.folders, hasLength(2));

        bloc.add(const AddFolderEvent('  work  '));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(bloc.state, isA<FoldersLoaded>());
        expect((bloc.state as FoldersLoaded).folders, hasLength(2));

        final Folder work = (bloc.state as FoldersLoaded).folders.firstWhere(
          (Folder f) => f.name == 'Work',
        );
        bloc.add(EditFolderEvent(work.copyWith(name: 'PERSONAL')));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(bloc.state, isA<FoldersLoaded>());
        final Folder afterFailedEdit = (bloc.state as FoldersLoaded).folders
            .firstWhere((Folder f) => f.id == work.id);
        expect(afterFailedEdit.name, 'Work');
      },
    );

    testWidgets(
      'FolderNameDialog blocks duplicate names when creating and clears error on edit',
      (WidgetTester tester) async {
        await folderRepository.addFolder('Work');
        final FoldersBloc bloc = createFoldersBloc()..add(const LoadFolders());
        addTearDown(bloc.close);

        await tester.pumpWidget(
          BlocProvider<FoldersBloc>.value(
            value: bloc,
            child: MaterialApp(
              scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
              theme: AppTheme.lightTheme,
              home: const FoldersPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.newFolderTitle));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), '  work  ');
        await tester.tap(find.text(AppStrings.createAction));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.folderNameDuplicateError), findsOneWidget);
        expect(find.text(AppStrings.newFolderTitle), findsWidgets);
        expect(await folderRepository.getFolders(), hasLength(1));

        await tester.enterText(find.byType(TextField), 'All');
        await tester.pump();
        expect(find.text(AppStrings.folderNameDuplicateError), findsNothing);

        await tester.tap(find.text(AppStrings.createAction));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.folderNameDuplicateError), findsOneWidget);
        expect(await folderRepository.getFolders(), hasLength(1));

        await tester.enterText(find.byType(TextField), 'Travel');
        await tester.tap(find.text(AppStrings.createAction));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.folderAddedMessage), findsOneWidget);
        final List<Folder> folders = await folderRepository.getFolders();
        expect(
          folders.map((Folder f) => f.name),
          containsAll(<String>['Work', 'Travel']),
        );
      },
    );

    testWidgets(
      'FolderNameDialog blocks colliding name on edit but allows recasing own name',
      (WidgetTester tester) async {
        await folderRepository.addFolder('Work');
        await folderRepository.addFolder('Personal');
        final FoldersBloc bloc = createFoldersBloc()..add(const LoadFolders());
        addTearDown(bloc.close);

        await tester.pumpWidget(
          BlocProvider<FoldersBloc>.value(
            value: bloc,
            child: MaterialApp(
              scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
              theme: AppTheme.lightTheme,
              home: const FoldersPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.longPress(find.text('Work'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.editAction));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.editFolderTitle), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'personal');
        await tester.tap(find.text(AppStrings.saveAction));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.folderNameDuplicateError), findsOneWidget);
        expect(find.text(AppStrings.editFolderTitle), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'WORK');
        await tester.tap(find.text(AppStrings.saveAction));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.folderUpdatedMessage), findsOneWidget);
        final List<Folder> folders = await folderRepository.getFolders();
        expect(
          folders.map((Folder f) => f.name),
          containsAll(<String>['WORK', 'Personal']),
        );
      },
    );
  });
}
