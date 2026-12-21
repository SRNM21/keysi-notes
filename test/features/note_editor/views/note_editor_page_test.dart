import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/image_picker_gateway.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/daos/folder_dao.dart';
import 'package:keysi_notes/core/database/daos/note_dao.dart';
import 'package:keysi_notes/core/database/repositories/folder_repository_impl.dart';
import 'package:keysi_notes/core/database/repositories/note_repository_impl.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/utils/image_format_utils.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/note_editor/utils/rich_text_editing_controller.dart';
import 'package:keysi_notes/features/note_editor/views/components/image_block_tile.dart';
import 'package:keysi_notes/features/note_editor/views/pages/note_editor_page.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';
import 'package:keysi_notes/features/shared/bloc/note_media_cubit.dart';
import 'package:keysi_notes/features/shared/views/components/note_item.dart';

class _FakeImagePickerGateway implements ImagePickerGateway {
  PickedImageFile? nextImage;

  @override
  Future<PickedImageFile?> pickImage({required String dialogTitle}) async {
    return nextImage;
  }
}

class _InMemoryNoteMediaRepository implements NoteMediaRepository {
  final Map<String, Uint8List> _bytesById = <String, Uint8List>{};
  final Map<String, String?> _noteIdByMediaId = <String, String?>{};
  int _counter = 0;
  int _generation = 0;
  bool cleanupCalled = false;

  String? noteIdFor(String mediaId) => _noteIdByMediaId[mediaId];

  @override
  int get cacheGeneration => _generation;

  @override
  Future<NoteMedia> saveImage({
    required Uint8List bytes,
    String? noteId,
  }) async {
    final InspectedImage inspected = ImageFormatUtils.inspect(bytes);
    final String id = 'mem-img-${++_counter}';
    _bytesById[id] = bytes;
    _noteIdByMediaId[id] = noteId;
    return NoteMedia(
      id: id,
      noteId: noteId,
      fileName: '$id.ksmedia',
      mimeType: inspected.mimeType,
      width: inspected.width,
      height: inspected.height,
      byteSize: bytes.length,
      createdAt: DateTime(2026, 12, 17),
    );
  }

  @override
  Future<Uint8List?> loadImageBytes(String mediaId) async =>
      _bytesById[mediaId];

  @override
  Future<void> syncNoteMedia({
    required String noteId,
    required Set<String> referencedMediaIds,
  }) async {
    for (final String id in referencedMediaIds) {
      _noteIdByMediaId[id] = noteId;
    }
  }

  @override
  Future<void> deleteMediaForNotes(List<String> noteIds) async {
    _generation++;
  }

  @override
  Future<void> cleanupUnreferencedMedia({
    Set<String> keepMediaIds = const <String>{},
  }) async {
    cleanupCalled = true;
  }

  @override
  Future<List<NoteMediaBackupEntry>> exportMediaByIds(
    Set<String> mediaIds,
  ) async => const <NoteMediaBackupEntry>[];

  @override
  Future<void> replaceAllMedia(List<NoteMediaBackupEntry> entries) async {
    _generation++;
  }
}

final Uint8List _testPngBytes = Uint8List.fromList(<int>[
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

void main() {
  group('NoteEditorPage rendering and editing', () {
    late AppDatabase db;
    late NoteRepository noteRepository;
    late FolderRepository folderRepository;
    late String publicNoteId;
    late String privateNoteId;
    late String checklistNoteId;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final NoteDao noteDao = NoteDao(db);
      final FolderDao folderDao = FolderDao(db);

      noteRepository = NoteRepositoryImpl(noteDao);
      folderRepository = FolderRepositoryImpl(folderDao, noteDao);

      final String folderId = await folderRepository.addFolder('Personal');
      publicNoteId = await noteRepository.addNote(
        'Public Test Note',
        'Sample public content',
        folderId: folderId,
      );
      privateNoteId = await noteRepository.addNote(
        'Private Test Note',
        'Sample private content',
        folderId: folderId,
      );
      await noteRepository.hideNotes(<String>[privateNoteId]);

      checklistNoteId = await noteRepository.addNote(
        'Groceries',
        NoteDocumentCodec.encode(
          NoteDocument(
            blocks: <NoteBlock>[
              NoteBlock(type: NoteBlockType.checkbox, text: 'Buy strawberries'),
              NoteBlock(
                type: NoteBlockType.checkbox,
                text: 'Matcha latte',
                isChecked: true,
              ),
            ],
          ),
        ),
        folderId: folderId,
      );
    });

    tearDown(() async {
      await db.close();
    });

    Widget buildEditor({String? noteId, ThemeData? theme}) {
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
            theme: theme ?? AppTheme.lightTheme,
            home: NoteEditorPage(noteId: noteId),
          ),
        ),
      );
    }

    void setKeyboardInset(WidgetTester tester, double logicalHeight) {
      final double dpr = tester.view.devicePixelRatio;
      tester.view.viewInsets = FakeViewPadding(bottom: logicalHeight * dpr);
    }

    TextField findBodyTextField(WidgetTester tester, {int index = 0}) {
      final Iterable<TextField> allFields = tester.widgetList<TextField>(
        find.byType(TextField),
      );
      final List<TextField> bodyFields = allFields
          .where(
            (TextField field) => field.controller is RichTextEditingController,
          )
          .toList();
      return bodyFields[index];
    }

    testWidgets(
      'opens existing note unfocused with cleared selection and hidden toolbar',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildEditor(noteId: publicNoteId));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Public Test Note'), findsOneWidget);
        expect(find.text('Sample public content'), findsOneWidget);
        expect(find.byTooltip(AppStrings.moveTooltip), findsOneWidget);
        expect(find.byTooltip(AppStrings.undoTooltip), findsOneWidget);
        expect(find.byTooltip(AppStrings.redoTooltip), findsOneWidget);
        expect(
          find.byKey(const Key(AppStrings.editorToolbarKey)),
          findsNothing,
        );

        final TextField titleField = tester.widget<TextField>(
          find.byKey(const Key(AppStrings.editorTitleFieldKey)),
        );
        final TextField bodyField = findBodyTextField(tester);

        expect(titleField.focusNode?.hasFocus, isFalse);
        expect(bodyField.focusNode?.hasFocus, isFalse);
        expect(titleField.controller?.selection.isValid, isFalse);
        expect(bodyField.controller?.selection.isValid, isFalse);
      },
    );

    testWidgets(
      'hides move to folder button on header when opening a private note',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildEditor(noteId: privateNoteId));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Private Test Note'), findsOneWidget);
        expect(find.text(AppStrings.vaultHeaderTitle), findsOneWidget);
        expect(find.byTooltip(AppStrings.moveTooltip), findsNothing);
        expect(find.byTooltip(AppStrings.undoTooltip), findsOneWidget);
      },
    );

    testWidgets(
      'opens checkbox note inside unified editor with interactive checkboxes',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildEditor(noteId: checklistNoteId));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Groceries'), findsOneWidget);
        expect(find.text('Buy strawberries'), findsOneWidget);
        expect(find.text('Matcha latte'), findsOneWidget);
        expect(find.byType(Checkbox), findsNWidgets(2));

        final Checkbox firstCheckbox = tester.widget<Checkbox>(
          find.byType(Checkbox).first,
        );
        expect(firstCheckbox.value, isFalse);

        await tester.tap(find.byType(Checkbox).first);
        await tester.pumpAndSettle();

        final Checkbox updatedCheckbox = tester.widget<Checkbox>(
          find.byType(Checkbox).first,
        );
        expect(updatedCheckbox.value, isTrue);
      },
    );

    testWidgets(
      'shows formatting toolbar above keyboard and hides it when keyboard closes',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpWidget(buildEditor(noteId: publicNoteId));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.editorToolbarKey)),
          findsNothing,
        );

        setKeyboardInset(tester, 280);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.editorToolbarKey)),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key(AppStrings.editorPrimaryToolbarKey)),
          findsOneWidget,
        );

        await tester.tap(find.text('Sample public content'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatToolbarTooltip));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.editorExpandedToolbarKey)),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip(AppStrings.closeFormatToolbarTooltip));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.editorPrimaryToolbarKey)),
          findsOneWidget,
        );

        setKeyboardInset(tester, 0);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key(AppStrings.editorToolbarKey)),
          findsNothing,
        );
      },
    );

    testWidgets(
      'preserves text selection and focus while applying inline styles and supports undo/redo',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        setKeyboardInset(tester, 280);
        await tester.pumpWidget(buildEditor(noteId: publicNoteId));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sample public content'));
        await tester.pumpAndSettle();

        final TextField bodyField = findBodyTextField(tester);
        final RichTextEditingController controller =
            bodyField.controller! as RichTextEditingController;

        controller.selection = const TextSelection(
          baseOffset: 7,
          extentOffset: 13,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatToolbarTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatBoldTooltip));
        await tester.pumpAndSettle();

        expect(bodyField.focusNode?.hasFocus, isTrue);
        expect(
          controller.selection,
          const TextSelection(baseOffset: 7, extentOffset: 13),
        );
        expect(controller.spans, hasLength(1));
        expect(controller.spans.first.style.bold, isTrue);

        await tester.tap(find.byTooltip(AppStrings.formatHighlightTooltip));
        await tester.pumpAndSettle();

        expect(
          controller.selection,
          const TextSelection(baseOffset: 7, extentOffset: 13),
        );
        expect(controller.spans.first.style.bold, isTrue);
        expect(controller.spans.first.style.highlight, isTrue);

        await tester.tap(find.byTooltip(AppStrings.undoTooltip));
        await tester.pumpAndSettle();

        expect(controller.spans.first.style.bold, isTrue);
        expect(controller.spans.first.style.highlight, isFalse);

        await tester.tap(find.byTooltip(AppStrings.redoTooltip));
        await tester.pumpAndSettle();

        expect(controller.spans.first.style.bold, isTrue);
        expect(controller.spans.first.style.highlight, isTrue);
      },
    );

    testWidgets(
      'applies block formats (heading, quote, alignment, indent, divider, checkbox) and persists merged note',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        setKeyboardInset(tester, 280);
        await tester.pumpWidget(buildEditor());
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key(AppStrings.editorTitleFieldKey)),
          'Unified Note',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(TextField).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'Centered Header');
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatToolbarTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatHeading2Tooltip));
        await tester.pumpAndSettle();

        final Finder alignCenter = find.byTooltip(
          AppStrings.formatAlignCenterTooltip,
        );
        await tester.ensureVisible(alignCenter);
        await tester.tap(alignCenter);
        await tester.pumpAndSettle();

        final Finder indentIn = find.byTooltip(
          AppStrings.formatIndentIncreaseTooltip,
        );
        await tester.ensureVisible(indentIn);
        await tester.tap(indentIn);
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.closeFormatToolbarTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatDividerTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatCheckboxTooltip));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).last, 'Buy roses');
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();

        final List<Note> savedNotes = await noteRepository.getPublicNotes();
        final Note saved = savedNotes.firstWhere(
          (Note n) => n.title == 'Unified Note',
        );
        final NoteDocument decoded = NoteDocumentCodec.decode(saved.content);

        expect(decoded.blocks, hasLength(3));
        expect(decoded.blocks[0].type, NoteBlockType.heading2);
        expect(decoded.blocks[0].text, 'Centered Header');
        expect(decoded.blocks[0].align, NoteTextAlign.center);
        expect(decoded.blocks[0].indentLevel, 1);
        expect(decoded.blocks[1].type, NoteBlockType.divider);
        expect(decoded.blocks[2].type, NoteBlockType.checkbox);
        expect(decoded.blocks[2].text, 'Buy roses');
      },
    );

    testWidgets(
      'resets focus and selection when opening and closing note editor from another route',
      (WidgetTester tester) async {
        final TextEditingController launcherController = TextEditingController(
          text: 'search text',
        );
        final FocusNode launcherFocus = FocusNode();
        addTearDown(() {
          launcherController.dispose();
          launcherFocus.dispose();
        });

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
              RepositoryProvider<FolderRepository>.value(
                value: folderRepository,
              ),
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
                theme: AppTheme.darkTheme,
                home: Builder(
                  builder: (BuildContext context) {
                    return Scaffold(
                      body: Column(
                        children: <Widget>[
                          TextField(
                            controller: launcherController,
                            focusNode: launcherFocus,
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      NoteEditorPage(noteId: publicNoteId),
                                ),
                              );
                            },
                            child: const Text('Open Editor'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        launcherFocus.requestFocus();
        launcherController.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 6,
        );
        await tester.pumpAndSettle();
        expect(launcherFocus.hasFocus, isTrue);

        await tester.tap(find.text('Open Editor'));
        await tester.pumpAndSettle();

        final TextField openedTitleField = tester.widget<TextField>(
          find.byKey(const Key(AppStrings.editorTitleFieldKey)),
        );
        final TextField openedBodyField = findBodyTextField(tester);

        expect(launcherFocus.hasFocus, isFalse);
        expect(openedTitleField.focusNode?.hasFocus, isFalse);
        expect(openedBodyField.focusNode?.hasFocus, isFalse);
        expect(openedTitleField.controller?.selection.isValid, isFalse);
        expect(openedBodyField.controller?.selection.isValid, isFalse);

        await tester.tap(find.text('Sample public content'));
        await tester.pumpAndSettle();

        final TextField bodyField = findBodyTextField(tester);
        bodyField.controller!.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 6,
        );
        await tester.pumpAndSettle();
        expect(bodyField.focusNode?.hasFocus, isTrue);

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();

        expect(find.text('Open Editor'), findsOneWidget);
        expect(launcherFocus.hasFocus, isFalse);
        expect(
          FocusManager.instance.primaryFocus,
          anyOf(isNull, isA<FocusScopeNode>()),
        );
      },
    );

    testWidgets(
      'renders cleanly without overflow on 375px portrait and landscape in both themes with keyboard open',
      (WidgetTester tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.view.resetViewInsets();
        });
        tester.view.devicePixelRatio = 1;

        for (final ThemeData theme in <ThemeData>[
          AppTheme.lightTheme,
          AppTheme.darkTheme,
        ]) {
          for (final (Size size, double inset) in <(Size, double)>[
            (const Size(375, 667), 260),
            (const Size(667, 375), 160),
          ]) {
            tester.view.physicalSize = size;
            setKeyboardInset(tester, inset);

            await tester.pumpWidget(
              KeyedSubtree(
                key: ValueKey<String>('${theme.brightness}_${size.width}'),
                child: buildEditor(noteId: publicNoteId, theme: theme),
              ),
            );
            await tester.pumpAndSettle();

            final Finder bodyFinder = find.text('Sample public content');
            await tester.ensureVisible(bodyFinder);
            await tester.tap(bodyFinder);
            await tester.pumpAndSettle();
            await tester.tap(find.byTooltip(AppStrings.formatToolbarTooltip));
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets(
      'NoteItem renders unified preview for mixed rich notes and checklists',
      (WidgetTester tester) async {
        final DateTime now = DateTime(2026, 12, 16, 18);
        final Note mixedNote = Note(
          id: 'mixed-1',
          title: 'Mixed Note',
          content: NoteDocumentCodec.encode(
            NoteDocument(
              blocks: <NoteBlock>[
                NoteBlock(
                  type: NoteBlockType.heading1,
                  text: 'Trip Plan',
                  spans: const <RichTextSpan>[
                    RichTextSpan(
                      start: 0,
                      end: 4,
                      style: RichInlineStyle(highlight: true, bold: true),
                    ),
                  ],
                ),
                NoteBlock(type: NoteBlockType.bulletList, text: 'Pack snacks'),
                NoteBlock(type: NoteBlockType.divider),
                NoteBlock(
                  type: NoteBlockType.checkbox,
                  text: 'Book tickets',
                  spans: const <RichTextSpan>[
                    RichTextSpan(
                      start: 0,
                      end: 4,
                      style: RichInlineStyle(bold: true),
                    ),
                  ],
                  isChecked: true,
                ),
              ],
            ),
          ),
          isPinned: false,
          isPrivate: false,
          createdAt: now,
          updatedAt: now,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: NoteItem(note: mixedNote, onTap: (_) {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Mixed Note'), findsOneWidget);
        expect(find.text('Book tickets'), findsOneWidget);
        expect(find.byType(Checkbox), findsOneWidget);
      },
    );

    testWidgets(
      'keeps non-text tools outside text toolbar and keeps focus mounted when toggling list on plain text',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        setKeyboardInset(tester, 280);
        await tester.pumpWidget(buildEditor(noteId: publicNoteId));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sample public content'));
        await tester.pumpAndSettle();

        expect(
          find.byTooltip(AppStrings.formatCheckboxTooltip),
          findsOneWidget,
        );
        expect(find.byTooltip(AppStrings.formatDividerTooltip), findsOneWidget);
        expect(find.byTooltip(AppStrings.formatToolbarTooltip), findsOneWidget);
        expect(
          find.byTooltip(AppStrings.formatBulletListTooltip),
          findsNothing,
        );
        expect(
          find.byTooltip(AppStrings.formatOrderedListTooltip),
          findsNothing,
        );

        final TextField bodyField = findBodyTextField(tester);
        final FocusNode focusNode = bodyField.focusNode!;
        final EditableTextState initialEditableState = tester
            .state<EditableTextState>(
              find.descendant(
                of: find.byWidget(bodyField),
                matching: find.byType(EditableText),
              ),
            );

        bool lostFocus = false;
        void focusListener() {
          if (!focusNode.hasFocus) {
            lostFocus = true;
          }
        }

        focusNode.addListener(focusListener);
        addTearDown(() => focusNode.removeListener(focusListener));

        await tester.tap(find.byTooltip(AppStrings.formatCheckboxTooltip));
        await tester.pumpAndSettle();

        expect(lostFocus, isFalse);
        expect(focusNode.hasFocus, isTrue);

        await tester.tap(find.byTooltip(AppStrings.formatCheckboxTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.formatToolbarTooltip));
        await tester.pumpAndSettle();

        expect(find.byTooltip(AppStrings.formatCheckboxTooltip), findsNothing);
        expect(find.byTooltip(AppStrings.formatDividerTooltip), findsNothing);
        expect(find.byTooltip(AppStrings.formatBoldTooltip), findsOneWidget);

        final Finder bulletBtn = find.byTooltip(
          AppStrings.formatBulletListTooltip,
        );
        await tester.ensureVisible(bulletBtn);
        await tester.tap(bulletBtn);
        await tester.pumpAndSettle();

        final TextField afterBulletField = findBodyTextField(tester);
        final EditableTextState afterBulletState = tester
            .state<EditableTextState>(
              find.descendant(
                of: find.byWidget(afterBulletField),
                matching: find.byType(EditableText),
              ),
            );

        expect(lostFocus, isFalse);
        expect(focusNode.hasFocus, isTrue);
        expect(identical(afterBulletState, initialEditableState), isTrue);

        final Finder orderedBtn = find.byTooltip(
          AppStrings.formatOrderedListTooltip,
        );
        await tester.ensureVisible(orderedBtn);
        await tester.tap(orderedBtn);
        await tester.pumpAndSettle();

        final Finder quoteBtn = find.byTooltip(AppStrings.formatQuoteTooltip);
        await tester.ensureVisible(quoteBtn);
        await tester.tap(quoteBtn);
        await tester.pumpAndSettle();

        expect(lostFocus, isFalse);
        expect(focusNode.hasFocus, isTrue);
      },
    );

    testWidgets(
      'displays toolbar tooltips above the toolbar where users can see them',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        setKeyboardInset(tester, 280);
        await tester.pumpWidget(buildEditor(noteId: publicNoteId));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sample public content'));
        await tester.pumpAndSettle();

        final Rect toolbarRect = tester.getRect(
          find.byKey(const Key(AppStrings.editorToolbarKey)),
        );

        await tester.longPress(
          find.byTooltip(AppStrings.formatCheckboxTooltip),
        );
        await tester.pumpAndSettle();

        final Finder tooltipText = find.text(AppStrings.formatCheckboxTooltip);
        expect(tooltipText, findsOneWidget);
        final Rect tooltipRect = tester.getRect(tooltipText);
        expect(tooltipRect.bottom, lessThan(toolbarRect.top));
      },
    );

    testWidgets(
      'inserts image from toolbar, views fullscreen, supports undo/redo, and persists on save',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        setKeyboardInset(tester, 280);

        final _InMemoryNoteMediaRepository mediaRepo =
            _InMemoryNoteMediaRepository();
        final _FakeImagePickerGateway pickerGateway = _FakeImagePickerGateway()
          ..nextImage = PickedImageFile(
            fileName: 'photo.png',
            bytes: _testPngBytes,
          );

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
              RepositoryProvider<FolderRepository>.value(
                value: folderRepository,
              ),
              RepositoryProvider<NoteMediaRepository>.value(value: mediaRepo),
              RepositoryProvider<ImagePickerGateway>.value(
                value: pickerGateway,
              ),
            ],
            child: MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<NoteMediaCubit>(
                  create: (_) => NoteMediaCubit(mediaRepository: mediaRepo),
                ),
                BlocProvider<FoldersBloc>(
                  create: (_) => FoldersBloc(
                    getFolders: GetFolders(folderRepository),
                    addFolder: AddFolder(folderRepository),
                    deleteFolders: DeleteFolders(folderRepository),
                    updateFolder: UpdateFolder(folderRepository),
                    pinFolders: PinFolders(folderRepository),
                    getNoteCount: GetNoteCount(noteRepository),
                  )..add(const LoadFolders()),
                ),
              ],
              child: MaterialApp(
                scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
                theme: AppTheme.lightTheme,
                home: const NoteEditorPage(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key(AppStrings.editorImageToolbarButtonKey)),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ImageBlockTile), findsOneWidget);
        expect(find.text('1 image'), findsOneWidget);

        final List<TextField> bodyFieldsAfterInsert = tester
            .widgetList<TextField>(find.byType(TextField))
            .where(
              (TextField field) =>
                  field.controller is RichTextEditingController,
            )
            .toList();
        expect(bodyFieldsAfterInsert, isEmpty);

        final Image tileImage = tester.widget<Image>(
          find.descendant(
            of: find.byType(ImageBlockTile),
            matching: find.byType(Image),
          ),
        );
        expect(tileImage.fit, BoxFit.cover);

        setKeyboardInset(tester, 0);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byType(ImageBlockTile));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(ImageBlockTile));
        await tester.pumpAndSettle();

        expect(find.byTooltip(AppStrings.minimizeImageTooltip), findsOneWidget);
        expect(find.byTooltip(AppStrings.viewImageTooltip), findsOneWidget);
        expect(find.byTooltip(AppStrings.removeImageTooltip), findsOneWidget);

        final Finder tileImageBoxFinder = find.descendant(
          of: find.byType(ImageBlockTile),
          matching: find.byType(AnimatedContainer),
        );
        final Size fullSize = tester.getSize(tileImageBoxFinder);
        final double fullAspectRatio = fullSize.width / fullSize.height;

        await tester.tap(find.byTooltip(AppStrings.minimizeImageTooltip));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final Size midShrinkSize = tester.getSize(tileImageBoxFinder);
        expect(midShrinkSize.width, lessThan(fullSize.width));
        expect(midShrinkSize.width, greaterThan(fullSize.width * 0.5));

        await tester.pumpAndSettle();

        final Size minimizedSize = tester.getSize(tileImageBoxFinder);
        expect(minimizedSize.width, closeTo(fullSize.width * 0.5, 0.5));
        expect(minimizedSize.height, closeTo(fullSize.height * 0.5, 0.5));
        expect(
          minimizedSize.width / minimizedSize.height,
          closeTo(fullAspectRatio, 0.01),
        );
        expect(find.byTooltip(AppStrings.maximizeImageTooltip), findsOneWidget);
        expect(find.byTooltip(AppStrings.minimizeImageTooltip), findsNothing);

        await tester.tap(find.byTooltip(AppStrings.maximizeImageTooltip));
        await tester.pumpAndSettle();

        final Size restoredSize = tester.getSize(tileImageBoxFinder);
        expect(restoredSize.width, closeTo(fullSize.width, 0.5));
        expect(restoredSize.height, closeTo(fullSize.height, 0.5));
        expect(find.byTooltip(AppStrings.minimizeImageTooltip), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.minimizeImageTooltip));
        await tester.pumpAndSettle();
        expect(find.byTooltip(AppStrings.maximizeImageTooltip), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.viewImageTooltip));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        final Finder lightboxFinder = find.byKey(
          const Key(AppStrings.imageLightboxKey),
        );
        expect(lightboxFinder, findsOneWidget);

        final Image lightboxImage = tester.widget<Image>(
          find.descendant(of: lightboxFinder, matching: find.byType(Image)),
        );
        expect(lightboxImage.fit, BoxFit.contain);

        final Finder lightboxTransformFinder = find
            .descendant(of: lightboxFinder, matching: find.byType(Transform))
            .first;

        final Offset center = tester.getCenter(lightboxFinder);
        final TestGesture finger1 = await tester.startGesture(
          center - const Offset(30, 0),
        );
        final TestGesture finger2 = await tester.startGesture(
          center + const Offset(30, 0),
        );
        await tester.pump();
        await finger1.moveTo(center - const Offset(90, 12));
        await finger2.moveTo(center + const Offset(90, 12));
        await tester.pump();

        final double zoomedInScale = tester
            .widget<Transform>(lightboxTransformFinder)
            .transform
            .getMaxScaleOnAxis();
        expect(zoomedInScale, greaterThan(1.5));

        await finger1.moveTo(center - const Offset(30, 0));
        await finger2.moveTo(center + const Offset(30, 0));
        await tester.pump();
        await finger1.up();
        await finger2.up();
        await tester.pumpAndSettle();

        final double zoomedOutScale = tester
            .widget<Transform>(lightboxTransformFinder)
            .transform
            .getMaxScaleOnAxis();
        expect(zoomedOutScale, closeTo(1, 0.05));

        await tester.tapAt(center);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(center);
        await tester.pumpAndSettle();

        final double doubleTapScale = tester
            .widget<Transform>(lightboxTransformFinder)
            .transform
            .getMaxScaleOnAxis();
        expect(
          doubleTapScale,
          closeTo(AppDimensions.lightboxDoubleTapScale, 0.05),
        );

        await tester.tap(find.byTooltip(AppStrings.closeTooltip));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.removeImageTooltip));
        await tester.pumpAndSettle();

        expect(find.byType(ImageBlockTile), findsNothing);

        await tester.tap(find.byTooltip(AppStrings.undoTooltip));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ImageBlockTile), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();

        final List<Note> notes = await noteRepository.getPublicNotes();
        final Note saved = notes.firstWhere(
          (Note n) => NoteDocumentCodec.extractImageIds(n.content).isNotEmpty,
        );
        final Set<String> imageIds = NoteDocumentCodec.extractImageIds(
          saved.content,
        );
        expect(imageIds, hasLength(1));
        expect(
          NoteDocumentCodec.decode(saved.content).blocks.first.isImageMinimized,
          isTrue,
        );
        expect(mediaRepo.noteIdFor(imageIds.first), saved.id);
        expect(mediaRepo.cleanupCalled, isTrue);
      },
    );

    testWidgets(
      'handles invalid picked image gracefully with snackbar without crashing editor',
      (WidgetTester tester) async {
        addTearDown(tester.view.resetViewInsets);
        setKeyboardInset(tester, 280);

        final _InMemoryNoteMediaRepository mediaRepo =
            _InMemoryNoteMediaRepository();
        final _FakeImagePickerGateway pickerGateway = _FakeImagePickerGateway()
          ..nextImage = PickedImageFile(
            fileName: 'notes.txt',
            bytes: Uint8List.fromList(<int>[
              0x6E,
              0x6F,
              0x74,
              0x20,
              0x69,
              0x6D,
            ]),
          );

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: <RepositoryProvider<dynamic>>[
              RepositoryProvider<NoteRepository>.value(value: noteRepository),
              RepositoryProvider<FolderRepository>.value(
                value: folderRepository,
              ),
              RepositoryProvider<NoteMediaRepository>.value(value: mediaRepo),
              RepositoryProvider<ImagePickerGateway>.value(
                value: pickerGateway,
              ),
            ],
            child: MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<NoteMediaCubit>(
                  create: (_) => NoteMediaCubit(mediaRepository: mediaRepo),
                ),
                BlocProvider<FoldersBloc>(
                  create: (_) => FoldersBloc(
                    getFolders: GetFolders(folderRepository),
                    addFolder: AddFolder(folderRepository),
                    deleteFolders: DeleteFolders(folderRepository),
                    updateFolder: UpdateFolder(folderRepository),
                    pinFolders: PinFolders(folderRepository),
                    getNoteCount: GetNoteCount(noteRepository),
                  )..add(const LoadFolders()),
                ),
              ],
              child: MaterialApp(
                scaffoldMessengerKey: Messenger.scaffoldMessengerKey,
                theme: AppTheme.darkTheme,
                home: NoteEditorPage(noteId: publicNoteId),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key(AppStrings.editorImageToolbarButtonKey)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ImageBlockTile), findsNothing);
        expect(find.text('Sample public content'), findsOneWidget);
        expect(find.text(AppStrings.imageInvalidError), findsOneWidget);
      },
    );

    testWidgets(
      'NoteItem renders image preview with count badge for multi-image notes',
      (WidgetTester tester) async {
        final DateTime now = DateTime(2026, 12, 16, 18);
        final Note photoNote = Note(
          id: 'photo-1',
          title: 'Memories',
          content: NoteDocumentCodec.encode(
            NoteDocument(
              blocks: <NoteBlock>[
                const NoteBlock.withId(
                  id: 'i1',
                  type: NoteBlockType.image,
                  imageId: 'media-1',
                  imageWidth: 100,
                  imageHeight: 100,
                ),
                const NoteBlock.withId(
                  id: 'i2',
                  type: NoteBlockType.image,
                  imageId: 'media-2',
                  imageWidth: 100,
                  imageHeight: 100,
                ),
                const NoteBlock.withId(id: 't1', text: 'Sunny afternoon'),
              ],
            ),
          ),
          isPinned: false,
          isPrivate: false,
          createdAt: now,
          updatedAt: now,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: NoteItem(note: photoNote, onTap: (_) {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Memories'), findsOneWidget);
        expect(find.text('Sunny afternoon'), findsOneWidget);
        expect(find.text('+1'), findsOneWidget);
        expect(find.text('2 images'), findsOneWidget);
      },
    );
  });
}
