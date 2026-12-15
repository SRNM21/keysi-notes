import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/checklist_converter.dart';
import 'package:keysi_notes/core/utils/logger.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/domain/usecases/get_folder.dart';
import 'package:keysi_notes/features/note_editor/services/note_save_service.dart';
import 'package:keysi_notes/features/note_editor/types/note_editor_status.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/move_notes.dart';

export 'package:keysi_notes/features/note_editor/types/note_editor_status.dart';

part 'note_editor_event.dart';
part 'note_editor_state.dart';

class NoteEditorBloc extends Bloc<NoteEditorEvent, NoteEditorState> {
  final GetNote getNote;
  final SaveService saveService;
  final MoveNotes moveNotes;
  final GetFolder getFolder;

  Timer? _debounceTimer;
  Timer? _statusResetTimer;

  NoteEditorBloc({
    required this.getNote,
    required this.saveService,
    required this.moveNotes,
    required this.getFolder,
  }) : super(NoteEditorState(updatedAt: DateTime.now())) {
    on<LoadNoteEvent>(_onLoadNote);
    on<TitleChangedEvent>(_onTitleChanged);
    on<ContentChangedEvent>(_onContentChanged);
    on<ChecklistItemAddedEvent>(_onChecklistItemAdded);
    on<ChecklistItemUpdatedEvent>(_onChecklistItemUpdated);
    on<ChecklistItemRemovedEvent>(_onChecklistItemRemoved);
    on<ChecklistItemToggledEvent>(_onChecklistItemToggled);
    on<ChecklistItemSplitEvent>(_onChecklistItemSplit);
    on<AutoSaveRequestedEvent>(_onAutoSaveRequested);
    on<MoveNoteFolderEvent>(_onMoveNoteFolder);
    on<_ResetStatusEvent>(_onResetStatus);
    on<_SaveStatusEvent>(_onSaveStatus);
  }

  Future<void> _onLoadNote(
    LoadNoteEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    emit(
      state.copyWith(status: NoteEditorStatus.loading, type: event.noteType),
    );

    List<ChecklistItem> checklistItems = <ChecklistItem>[];

    if (event.noteId == null) {
      if (event.noteType == NoteType.list) {
        checklistItems = <ChecklistItem>[ChecklistItem(text: '')];
      }

      emit(
        state.copyWith(
          status: NoteEditorStatus.loaded,
          type: event.noteType,
          checklistItems: checklistItems,
          isPrivate: false,
          clearFolder: true,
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

    if (note.type == NoteType.list) {
      checklistItems = ChecklistConverter.decode(note.content);
    }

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
        title: note.title,
        content: note.content,
        type: note.type,
        checklistItems: checklistItems,
        isPinned: note.isPinned,
        isPrivate: note.isPrivate,
        updatedAt: note.updatedAt,
      ),
    );
  }

  void _onTitleChanged(TitleChangedEvent event, Emitter<NoteEditorState> emit) {
    if (state.title == event.title) return;

    emit(state.copyWith(title: event.title));
    _scheduleAutoSave();
  }

  void _onContentChanged(
    ContentChangedEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    if (state.content == event.content) return;

    emit(state.copyWith(content: event.content, updatedAt: DateTime.now()));
    _scheduleAutoSave();
  }

  void _onChecklistItemAdded(
    ChecklistItemAddedEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final List<ChecklistItem> updatedList = List<ChecklistItem>.from(
      state.checklistItems,
    )..insert(event.index + 1, ChecklistItem(text: event.text));

    _emitChecklistUpdate(updatedList, emit);
  }

  void _onChecklistItemUpdated(
    ChecklistItemUpdatedEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final List<ChecklistItem> updatedList = state.checklistItems.map((
      ChecklistItem item,
    ) {
      if (item.id == event.id && item.text != event.text) {
        return item.copyWith(text: event.text);
      }
      return item;
    }).toList();

    _emitChecklistUpdate(updatedList, emit);
  }

  void _onChecklistItemRemoved(
    ChecklistItemRemovedEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final List<ChecklistItem> updatedList = state.checklistItems
        .where((ChecklistItem item) => item.id != event.id)
        .toList();

    _emitChecklistUpdate(updatedList, emit);
  }

  void _onChecklistItemToggled(
    ChecklistItemToggledEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final List<ChecklistItem> updatedList = state.checklistItems.map((
      ChecklistItem item,
    ) {
      if (item.id == event.id) {
        return item.copyWith(isCompleted: !item.isCompleted);
      }
      return item;
    }).toList();

    _emitChecklistUpdate(updatedList, emit);
  }

  void _onChecklistItemSplit(
    ChecklistItemSplitEvent event,
    Emitter<NoteEditorState> emit,
  ) {
    final int index = state.checklistItems.indexWhere(
      (ChecklistItem item) => item.id == event.id,
    );
    if (index == -1) return;

    final List<ChecklistItem> updatedList = List<ChecklistItem>.from(
      state.checklistItems,
    );

    final ChecklistItem originalItem = updatedList[index];
    updatedList[index] = originalItem.copyWith(text: event.lines.first);

    for (int i = 1; i < event.lines.length; i++) {
      updatedList.insert(index + i, ChecklistItem(text: event.lines[i]));
    }

    _emitChecklistUpdate(updatedList, emit);
  }

  void _emitChecklistUpdate(
    List<ChecklistItem> updatedList,
    Emitter<NoteEditorState> emit,
  ) {
    emit(
      state.copyWith(checklistItems: updatedList, updatedAt: DateTime.now()),
    );
    _scheduleAutoSave();
  }

  Future<void> _onAutoSaveRequested(
    AutoSaveRequestedEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    try {
      final String? newId = await _saveState(state);

      if (newId != null) {
        emit(state.copyWith(id: newId));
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

    emit(state.copyWith(isMoving: true));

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

      if (event.folderId == null) {
        emit(
          state.copyWith(
            isMoving: false,
            clearFolder: true,
            status: NoteEditorStatus.saved,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isMoving: false,
            folderId: event.folderId,
            folderName: destinationName,
            status: NoteEditorStatus.saved,
          ),
        );
      }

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
      emit(state.copyWith(status: NoteEditorStatus.loaded));
    }
  }

  void _onSaveStatus(_SaveStatusEvent event, Emitter<NoteEditorState> emit) {
    emit(state.copyWith(status: NoteEditorStatus.saved));
  }

  Future<String?> _saveState(
    NoteEditorState snapshot, {
    String? folderIdOverride,
  }) {
    return saveService.saveNote(
      id: snapshot.id,
      title: snapshot.title,
      content: snapshot.content,
      type: snapshot.type,
      checklistItems: snapshot.checklistItems,
      isPinned: snapshot.isPinned,
      folderId: folderIdOverride ?? snapshot.folderId,
    );
  }

  Future<String?> saveSnapshot(NoteEditorState snapshot) =>
      _saveState(snapshot);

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
