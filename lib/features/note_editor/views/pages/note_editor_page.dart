import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/extensions/note_editor.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/services/note_save_service.dart';
import 'package:keysi_notes/features/note_editor/views/layouts/note_editor_layout.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/move_folder_sheet.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class NoteEditorPage extends StatelessWidget {
  final NoteType type;
  final String? noteId;

  const NoteEditorPage({super.key, required this.type, this.noteId});

  @override
  Widget build(BuildContext context) {
    return BlocLayout<NoteEditorBloc, NoteEditorState>(
      create: (BuildContext context) {
        final NoteRepository noteRepo = context.read<NoteRepository>();
        final FolderRepository folderRepo = context.read<FolderRepository>();

        return NoteEditorBloc(
          getNote: GetNote(noteRepo),
          saveService: SaveService(
            addNote: AddNote(noteRepo),
            updateNote: UpdateNote(noteRepo),
            getNote: GetNote(noteRepo),
          ),
          moveNotes: MoveNotes(noteRepo),
          getFolder: GetFolder(folderRepo),
        )..add(LoadNoteEvent(noteId: noteId, noteType: type));
      },
      listenWhen: (NoteEditorState previous, NoteEditorState current) =>
          previous.isMoving &&
          !current.isMoving &&
          current.status == NoteEditorStatus.saved,
      listener: (BuildContext context, NoteEditorState state) {
        final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
        if (notesBloc != null && !notesBloc.isClosed) {
          notesBloc.add(const LoadNotes());
        }

        final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();
        if (foldersBloc != null && !foldersBloc.isClosed) {
          foldersBloc.add(const LoadFolders());
        }
      },
      buildWhen: (_, _) => false,
      builder: (_, _) => const NoteEditorView(),
    );
  }
}

class NoteEditorView extends StatefulWidget {
  const NoteEditorView({super.key});

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  late final AppLifecycleListener _appLifecycleListener;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();

    _appLifecycleListener = AppLifecycleListener(
      onInactive: _requestAutoSave,
      onHide: _requestAutoSave,
    );
  }

  void _requestAutoSave() {
    if (mounted) {
      context.noteEditorBloc.add(const AutoSaveRequestedEvent());
    }
  }

  @override
  void dispose() {
    _appLifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NoteEditorBloc, NoteEditorState>(
      buildWhen: (NoteEditorState previous, NoteEditorState current) =>
          previous.status != current.status ||
          previous.type != current.type ||
          previous.errorMessage != current.errorMessage,
      builder: (BuildContext context, NoteEditorState state) {
        return NoteEditorLayout(
          state: state,
          onBack: () => _handleOnPopInvokedWithResult(false, null),
          onMove: () => _showMoveFolderSheet(context),
          onPopInvokedWithResult: _handleOnPopInvokedWithResult,
        );
      },
    );
  }

  void _showMoveFolderSheet(BuildContext context) {
    final NoteEditorBloc editorBloc = context.noteEditorBloc;
    MoveFolderSheet.show(
      context: context,
      onFolderSelected: (String? folderId) {
        editorBloc.add(MoveNoteFolderEvent(folderId));
      },
    );
  }

  void _handleOnPopInvokedWithResult(bool didPop, Object? result) {
    if (didPop || _isClosing) return;
    _isClosing = true;
    unawaited(_saveAndClose());
  }

  Future<void> _saveAndClose() async {
    final NoteEditorBloc editorBloc = context.noteEditorBloc;
    final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
    final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();

    editorBloc.cancelDebounce();
    final NoteEditorState snapshot = editorBloc.state;

    try {
      await editorBloc.saveSnapshot(snapshot);
    } catch (_) {}

    if (notesBloc != null && !notesBloc.isClosed) {
      notesBloc.add(const LoadNotes());
    }
    if (foldersBloc != null && !foldersBloc.isClosed) {
      foldersBloc.add(const LoadFolders());
    }

    if (mounted) {
      NavigationUtils.pop(context);
    }
  }
}
