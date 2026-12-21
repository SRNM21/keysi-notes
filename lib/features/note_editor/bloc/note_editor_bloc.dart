import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/image_picker_gateway.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/utils/logger.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/core/utils/rich_text_span_utils.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/domain/usecases/get_folder.dart';
import 'package:keysi_notes/features/note_editor/services/note_save_service.dart';
import 'package:keysi_notes/features/note_editor/types/editor_selection_target.dart';
import 'package:keysi_notes/features/note_editor/types/note_editor_status.dart';
import 'package:keysi_notes/features/note_editor/utils/note_document_engine.dart';
import 'package:keysi_notes/features/note_editor/utils/note_editor_history.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/move_notes.dart';

export 'package:keysi_notes/features/note_editor/types/editor_selection_target.dart';
export 'package:keysi_notes/features/note_editor/types/note_editor_status.dart';

part 'note_editor_event.dart';
part 'note_editor_state.dart';

class NoteEditorBloc extends Bloc<NoteEditorEvent, NoteEditorState> {
  final GetNote getNote;
  final SaveService saveService;
  final MoveNotes moveNotes;
  final GetFolder getFolder;
  final ImagePickerGateway? imagePickerGateway;
  final NoteMediaRepository? noteMediaRepository;
  final NoteEditorHistory _history;

  Timer? _debounceTimer;
  Timer? _statusResetTimer;

  NoteEditorBloc({
    required this.getNote,
    required this.saveService,
    required this.moveNotes,
    required this.getFolder,
    this.imagePickerGateway,
    this.noteMediaRepository,
    NoteEditorHistory? history,
  }) : _history = history ?? NoteEditorHistory(),
       super(NoteEditorState(updatedAt: DateTime.now())) {
    on<LoadNoteEvent>(_onLoadNote);
    on<TitleChangedEvent>(_onTitleChanged);
    on<BlockTextChangedEvent>(_onBlockTextChanged);
    on<SelectionChangedEvent>(_onSelectionChanged);
    on<ToggleInlineStyleEvent>(_onToggleInlineStyle);
    on<ToggleBlockTypeEvent>(_onToggleBlockType);
    on<SetBlockAlignmentEvent>(_onSetBlockAlignment);
    on<AdjustBlockIndentEvent>(_onAdjustBlockIndent);
    on<InsertDividerEvent>(_onInsertDivider);
    on<DeleteDividerEvent>(_onDeleteDivider);
    on<PickAndInsertImageEvent>(_onPickAndInsertImage);
    on<DeleteImageEvent>(_onDeleteImage);
    on<ToggleImageSizeEvent>(_onToggleImageSize);
    on<ToggleCheckboxEvent>(_onToggleCheckbox);
    on<BlockBackspaceAtStartEvent>(_onBlockBackspaceAtStart);
    on<FocusTrailingBlockEvent>(_onFocusTrailingBlock);
    on<ToggleFormattingBarEvent>(_onToggleFormattingBar);
    on<ResetFocusAndSelectionEvent>(_onResetFocusAndSelection);
    on<UndoEvent>(_onUndo);
    on<RedoEvent>(_onRedo);
    on<AutoSaveRequestedEvent>(_onAutoSaveRequested);
    on<MoveNoteFolderEvent>(_onMoveNoteFolder);
    on<_ResetStatusEvent>(_onResetStatus);
    on<_SaveStatusEvent>(_onSaveStatus);
  }

  Future<void> _onLoadNote(
    LoadNoteEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    _history.clear();
    emit(state.copyWith(status: NoteEditorStatus.loading));

    if (event.noteId == null) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.loaded,
          title: '',
          document: NoteDocument.empty(),
          isPrivate: false,
          clearFolder: true,
          clearFocusedBlock: true,
          isTitleFocused: false,
          selectionStart: 0,
          selectionEnd: 0,
          activeInlineStyle: RichInlineStyle.empty,
          isFormattingBarExpanded: false,
          documentRevision: state.documentRevision + 1,
          selectionTarget: const EditorSelectionTarget.cleared(),
          canUndo: false,
          canRedo: false,
        ),
      );
      return;
    }

    final Note? note = await getNote(event.noteId!);
    if (note == null) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.error,
          errorMessage: AppStrings.noteNotFoundError,
        ),
      );
      return;
    }

    final NoteDocument document = NoteDocumentCodec.decode(note.content);

    String? folderName;
    if (note.folderId != null) {
      final Folder? folder = await getFolder(note.folderId!);
      folderName = folder?.name;
    }

    emit(
      state.copyWith(
        status: NoteEditorStatus.loaded,
        id: note.id,
        folderId: note.folderId,
        folderName: folderName,
        clearFolder: note.folderId == null,
        title: note.title,
        document: document,
        isPinned: note.isPinned,
        isPrivate: note.isPrivate,
        updatedAt: note.updatedAt,
        clearFocusedBlock: true,
        isTitleFocused: false,
        selectionStart: 0,
        selectionEnd: 0,
        activeInlineStyle: RichInlineStyle.empty,
        isFormattingBarExpanded: false,
        documentRevision: state.documentRevision + 1,
        selectionTarget: const EditorSelectionTarget.cleared(),
        canUndo: false,
        canRedo: false,
      ),
    );
  }

  void _onTitleChanged(TitleChangedEvent event, Emitter<NoteEditorState> emit) {
    if (state.title == event.title) {
      return;
    }

    _history.recordTyping(
      beforeSnapshot: _snapshotOfCurrent(
        selectionOverride: EditorSelectionTarget.title(
          offset: state.title.length,
        ),
      ),
      fieldKey: AppStrings.editorTitleFieldKey,
      isInsertion: event.isInsertion,
      forceBoundary: event.forceHistoryBoundary,
    );

    emit(
      state.copyWith(
        title: event.title,
        updatedAt: DateTime.now(),
        clearSelectionTarget: true,
        canUndo: _history.canUndo,
        canRedo: _history.canRedo,
      ),
    );
    _scheduleAutoSave();
  }

  void _onBlockTextChanged(
    BlockTextChangedEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteBlock? beforeBlock = state.document.findBlock(event.blockId);
    final NoteDocumentMutation mutation = NoteDocumentEngine.updateBlockText(
      document: state.document,
      blockId: event.blockId,
      newText: event.text,
      newSpans: event.spans,
      cursorOffset: event.cursorOffset,
    );

    if (!mutation.didChange) {
      return;
    }

    final NoteEditorSnapshot beforeSnapshot = _snapshotOfCurrent(
      selectionOverride: beforeBlock == null
          ? null
          : EditorSelectionTarget.collapsed(
              blockId: beforeBlock.id,
              offset: state.selectionStart.clamp(0, beforeBlock.text.length),
            ),
    );

    if (mutation.requiresControllerSync) {
      _history.recordDiscrete(beforeSnapshot);
      _emitMutation(mutation, emit);
      return;
    }

    _history.recordTyping(
      beforeSnapshot: beforeSnapshot,
      fieldKey: event.blockId,
      isInsertion: event.isInsertion,
      forceBoundary: event.forceHistoryBoundary,
    );

    emit(
      state.copyWith(
        document: mutation.document,
        updatedAt: DateTime.now(),
        focusedBlockId: event.blockId,
        isTitleFocused: false,
        selectionStart: event.cursorOffset,
        selectionEnd: event.cursorOffset,
        clearSelectionTarget: true,
        canUndo: _history.canUndo,
        canRedo: _history.canRedo,
      ),
    );
    _scheduleAutoSave();
  }

  void _onSelectionChanged(
    SelectionChangedEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    if (state.focusedBlockId == event.blockId &&
        state.isTitleFocused == event.isTitleFocused &&
        state.selectionStart == event.selectionStart &&
        state.selectionEnd == event.selectionEnd &&
        state.activeInlineStyle == event.activeInlineStyle) {
      return;
    }

    emit(
      state.copyWith(
        focusedBlockId: event.blockId,
        clearFocusedBlock: event.blockId == null,
        isTitleFocused: event.isTitleFocused,
        selectionStart: event.selectionStart,
        selectionEnd: event.selectionEnd,
        activeInlineStyle: event.activeInlineStyle,
        clearSelectionTarget: true,
      ),
    );
  }

  void _onToggleInlineStyle(
    ToggleInlineStyleEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    if (event.end <= event.start) {
      emit(
        state.copyWith(
          focusedBlockId: event.blockId,
          isTitleFocused: false,
          activeInlineStyle: state.activeInlineStyle.toggled(event.attribute),
          clearSelectionTarget: true,
        ),
      );
      return;
    }

    final NoteDocumentMutation mutation = NoteDocumentEngine.toggleInlineStyle(
      document: state.document,
      blockId: event.blockId,
      start: event.start,
      end: event.end,
      attribute: event.attribute,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onToggleBlockType(
    ToggleBlockTypeEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.toggleBlockType(
      document: state.document,
      blockId: event.blockId,
      selectionStart: event.selectionStart,
      selectionEnd: event.selectionEnd,
      targetType: event.targetType,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onSetBlockAlignment(
    SetBlockAlignmentEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.setAlignment(
      document: state.document,
      blockId: event.blockId,
      selectionStart: event.selectionStart,
      selectionEnd: event.selectionEnd,
      align: event.align,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onAdjustBlockIndent(
    AdjustBlockIndentEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.adjustIndent(
      document: state.document,
      blockId: event.blockId,
      selectionStart: event.selectionStart,
      selectionEnd: event.selectionEnd,
      delta: event.delta,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onInsertDivider(
    InsertDividerEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.insertDivider(
      document: state.document,
      blockId: event.blockId,
      selectionStart: event.selectionStart,
      selectionEnd: event.selectionEnd,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onDeleteDivider(
    DeleteDividerEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.deleteDivider(
      document: state.document,
      blockId: event.blockId,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  Future<void> _onPickAndInsertImage(
    PickAndInsertImageEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    if (state.isInsertingImage ||
        imagePickerGateway == null ||
        noteMediaRepository == null) {
      return;
    }

    emit(state.copyWith(isInsertingImage: true, clearSelectionTarget: true));

    try {
      final PickedImageFile? picked = await imagePickerGateway!.pickImage(
        dialogTitle: AppStrings.pickImageDialogTitle,
      );
      if (isClosed) {
        return;
      }

      if (picked == null) {
        emit(
          state.copyWith(isInsertingImage: false, clearSelectionTarget: true),
        );
        return;
      }

      final NoteMedia savedMedia = await noteMediaRepository!.saveImage(
        bytes: picked.bytes,
        noteId: state.id,
      );
      if (isClosed) {
        return;
      }

      final NoteDocumentMutation mutation = NoteDocumentEngine.insertImage(
        document: state.document,
        blockId: event.blockId,
        selectionStart: event.selectionStart,
        selectionEnd: event.selectionEnd,
        imageId: savedMedia.id,
        imageWidth: savedMedia.width,
        imageHeight: savedMedia.height,
      );

      _history.recordDiscrete(_snapshotOfCurrent());
      _emitMutation(mutation, emit, isInsertingImage: false);
    } on NoteMediaException catch (error) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          isInsertingImage: false,
          feedbackMessage: error.message,
          feedbackRevision: state.feedbackRevision + 1,
          clearSelectionTarget: true,
        ),
      );
    } catch (e, st) {
      Logger.log('Error inserting image: $e', error: e, stackTrace: st);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          isInsertingImage: false,
          feedbackMessage: AppStrings.imageInsertErrorMessage,
          feedbackRevision: state.feedbackRevision + 1,
          clearSelectionTarget: true,
        ),
      );
    }
  }

  void _onDeleteImage(DeleteImageEvent event, Emitter<NoteEditorState> emit) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.deleteImage(
      document: state.document,
      blockId: event.blockId,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onToggleImageSize(
    ToggleImageSizeEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.toggleImageSize(
      document: state.document,
      blockId: event.blockId,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onToggleCheckbox(
    ToggleCheckboxEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation = NoteDocumentEngine.toggleCheckbox(
      document: state.document,
      blockId: event.blockId,
    );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onBlockBackspaceAtStart(
    BlockBackspaceAtStartEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation =
        NoteDocumentEngine.handleBackspaceAtStart(
          document: state.document,
          blockId: event.blockId,
        );

    _applyDiscreteMutation(mutation, emit);
  }

  void _onFocusTrailingBlock(
    FocusTrailingBlockEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final NoteDocumentMutation mutation =
        NoteDocumentEngine.ensureTrailingTextBlock(state.document);
    if (mutation.didChange) {
      _applyDiscreteMutation(mutation, emit);
      return;
    }

    final EditorSelectionTarget? target = mutation.selectionTarget;
    if (target == null || target.blockId == null) {
      return;
    }

    final NoteBlock? block = state.document.findBlock(target.blockId!);
    emit(
      state.copyWith(
        focusedBlockId: target.blockId,
        isTitleFocused: false,
        selectionStart: target.baseOffset,
        selectionEnd: target.extentOffset,
        activeInlineStyle: block == null
            ? RichInlineStyle.empty
            : RichTextSpanUtils.styleAtOffset(block.spans, target.baseOffset),
        documentRevision: state.documentRevision + 1,
        selectionTarget: target,
      ),
    );
  }

  void _onToggleFormattingBar(
    ToggleFormattingBarEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final bool next = event.expanded ?? !state.isFormattingBarExpanded;
    if (state.isFormattingBarExpanded == next) {
      return;
    }

    emit(
      state.copyWith(isFormattingBarExpanded: next, clearSelectionTarget: true),
    );
  }

  void _onResetFocusAndSelection(
    ResetFocusAndSelectionEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    emit(
      state.copyWith(
        clearFocusedBlock: true,
        isTitleFocused: false,
        selectionStart: 0,
        selectionEnd: 0,
        activeInlineStyle: RichInlineStyle.empty,
        isFormattingBarExpanded: false,
        documentRevision: state.documentRevision + 1,
        selectionTarget: const EditorSelectionTarget.cleared(),
      ),
    );
  }

  void _onUndo(UndoEvent event, Emitter<NoteEditorState> emit) {
    final NoteEditorSnapshot? restored = _history.undo(_snapshotOfCurrent());
    if (restored == null) {
      return;
    }

    _emitRestoredSnapshot(restored, emit);
  }

  void _onRedo(RedoEvent event, Emitter<NoteEditorState> emit) {
    final NoteEditorSnapshot? restored = _history.redo(_snapshotOfCurrent());
    if (restored == null) {
      return;
    }

    _emitRestoredSnapshot(restored, emit);
  }

  void _applyDiscreteMutation(
    NoteDocumentMutation mutation,
    Emitter<NoteEditorState> emit,
  ) {
    if (!mutation.didChange) {
      return;
    }

    _history.recordDiscrete(_snapshotOfCurrent());
    _emitMutation(mutation, emit);
  }

  void _emitMutation(
    NoteDocumentMutation mutation,
    Emitter<NoteEditorState> emit, {
    bool? isInsertingImage,
  }) {
    final EditorSelectionTarget? target = mutation.selectionTarget;
    final bool clearsFocus = target != null && target.clearFocus;
    final String? nextFocusedId = clearsFocus
        ? null
        : (target?.blockId ?? state.focusedBlockId);
    final int nextStart = clearsFocus
        ? 0
        : (target?.baseOffset ?? state.selectionStart);
    final int nextEnd = clearsFocus
        ? 0
        : (target?.extentOffset ?? state.selectionEnd);
    final NoteBlock? nextBlock = nextFocusedId == null
        ? null
        : mutation.document.findBlock(nextFocusedId);

    final RichInlineStyle nextInlineStyle =
        nextBlock != null && nextBlock.isTextBlock
        ? RichTextSpanUtils.commonStyleInRange(
            nextBlock.spans,
            nextStart.clamp(0, nextBlock.text.length),
            nextEnd.clamp(0, nextBlock.text.length),
          )
        : RichInlineStyle.empty;

    emit(
      state.copyWith(
        document: mutation.document,
        updatedAt: DateTime.now(),
        isInsertingImage: isInsertingImage,
        documentRevision: mutation.requiresControllerSync
            ? state.documentRevision + 1
            : state.documentRevision,
        selectionTarget: mutation.requiresControllerSync ? target : null,
        clearSelectionTarget: !mutation.requiresControllerSync,
        focusedBlockId: nextFocusedId,
        clearFocusedBlock: nextFocusedId == null,
        isTitleFocused: clearsFocus
            ? false
            : (target?.focusTitle ?? state.isTitleFocused),
        selectionStart: nextStart,
        selectionEnd: nextEnd,
        activeInlineStyle: nextInlineStyle,
        canUndo: _history.canUndo,
        canRedo: _history.canRedo,
      ),
    );
    _scheduleAutoSave();
  }

  void _emitRestoredSnapshot(
    NoteEditorSnapshot snapshot,
    Emitter<NoteEditorState> emit,
  ) {
    final EditorSelectionTarget? target = snapshot.selectionTarget;
    final String? nextBlockId = target?.blockId;
    final bool focusTitle = target?.focusTitle ?? false;
    final NoteBlock? block = nextBlockId == null
        ? null
        : snapshot.document.findBlock(nextBlockId);
    final int baseOffset = target?.baseOffset ?? 0;
    final int extentOffset = target?.extentOffset ?? 0;

    final RichInlineStyle nextInlineStyle = block != null && block.isTextBlock
        ? RichTextSpanUtils.commonStyleInRange(
            block.spans,
            baseOffset.clamp(0, block.text.length),
            extentOffset.clamp(0, block.text.length),
          )
        : RichInlineStyle.empty;

    emit(
      state.copyWith(
        title: snapshot.title,
        document: snapshot.document,
        updatedAt: DateTime.now(),
        documentRevision: state.documentRevision + 1,
        selectionTarget: target ?? const EditorSelectionTarget.cleared(),
        focusedBlockId: nextBlockId,
        clearFocusedBlock: nextBlockId == null,
        isTitleFocused: focusTitle,
        selectionStart: baseOffset,
        selectionEnd: extentOffset,
        activeInlineStyle: nextInlineStyle,
        canUndo: _history.canUndo,
        canRedo: _history.canRedo,
      ),
    );
    _scheduleAutoSave();
  }

  NoteEditorSnapshot _snapshotOfCurrent({
    EditorSelectionTarget? selectionOverride,
  }) {
    final EditorSelectionTarget? target =
        selectionOverride ??
        (state.isTitleFocused
            ? EditorSelectionTarget.title(offset: state.title.length)
            : state.focusedBlockId != null
            ? EditorSelectionTarget.range(
                blockId: state.focusedBlockId!,
                start: state.selectionStart,
                end: state.selectionEnd,
              )
            : null);

    return NoteEditorSnapshot(
      title: state.title,
      document: state.document,
      selectionTarget: target,
    );
  }

  Future<void> _onAutoSaveRequested(
    AutoSaveRequestedEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    try {
      final String? newId = await _saveState(state);

      if (newId != null) {
        emit(state.copyWith(id: newId, clearSelectionTarget: true));
      }

      add(const _SaveStatusEvent());
      _scheduleStatusReset();
    } catch (e, st) {
      Logger.log('Error saving note: $e', error: e, stackTrace: st);
    }
  }

  Future<void> _onMoveNoteFolder(
    MoveNoteFolderEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    if (state.isMoving || state.isPrivate) {
      return;
    }

    if (state.folderId == event.folderId) {
      return;
    }

    emit(state.copyWith(isMoving: true, clearSelectionTarget: true));

    try {
      String? destinationName;
      if (event.folderId != null) {
        final Folder? destinationFolder = await getFolder(event.folderId!);
        if (destinationFolder == null) {
          emit(
            state.copyWith(
              isMoving: false,
              status: NoteEditorStatus.error,
              errorMessage: AppStrings.folderUnavailableError,
            ),
          );
          return;
        }
        destinationName = destinationFolder.name;
      }

      if (state.id != null) {
        await moveNotes(noteIds: <String>[state.id!], folderId: event.folderId);
      } else {
        final String? newId = await _saveState(
          state,
          folderIdOverride: event.folderId,
        );
        if (newId != null) {
          emit(state.copyWith(id: newId));
        }
      }

      emit(
        state.copyWith(
          isMoving: false,
          folderId: event.folderId,
          folderName: destinationName,
          clearFolder: event.folderId == null,
          status: NoteEditorStatus.saved,
          clearSelectionTarget: true,
        ),
      );

      _scheduleStatusReset();
    } catch (e, st) {
      Logger.log('Error moving note to folder: $e', error: e, stackTrace: st);
      emit(
        state.copyWith(
          isMoving: false,
          status: NoteEditorStatus.error,
          errorMessage: AppStrings.failedMoveNoteMessage(e),
        ),
      );
    }
  }

  void _onResetStatus(_ResetStatusEvent event, Emitter<NoteEditorState> emit) {
    if (state.status == NoteEditorStatus.saved) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.loaded,
          clearSelectionTarget: true,
        ),
      );
    }
  }

  void _onSaveStatus(_SaveStatusEvent event, Emitter<NoteEditorState> emit) {
    emit(
      state.copyWith(
        status: NoteEditorStatus.saved,
        clearSelectionTarget: true,
      ),
    );
  }

  Future<String?> _saveState(
    NoteEditorState snapshot, {
    String? folderIdOverride,
  }) {
    return saveService.saveNote(
      id: snapshot.id,
      title: snapshot.title,
      document: snapshot.document,
      isPinned: snapshot.isPinned,
      folderId: folderIdOverride ?? snapshot.folderId,
    );
  }

  Future<String?> saveSnapshot(NoteEditorState snapshot) =>
      _saveState(snapshot);

  Future<void> cleanupOrphanedMedia() async {
    try {
      await noteMediaRepository?.cleanupUnreferencedMedia();
    } catch (_) {}
  }

  void _scheduleAutoSave() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(AppDimensions.autoSaveDebounceDuration, () {
      if (!isClosed) {
        add(const AutoSaveRequestedEvent());
      }
    });
  }

  void _scheduleStatusReset() {
    _statusResetTimer?.cancel();
    _statusResetTimer = Timer(AppDimensions.autoSaveStatusResetDuration, () {
      if (!isClosed) {
        add(const _ResetStatusEvent());
      }
    });
  }

  void cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _statusResetTimer?.cancel();
    return super.close();
  }
}

final class _ResetStatusEvent extends NoteEditorEvent {
  const _ResetStatusEvent();
}

final class _SaveStatusEvent extends NoteEditorEvent {
  const _SaveStatusEvent();
}
