import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/notes/domain/usecases/get_note_count.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';
import 'package:keysi_notes/features/shared/utils/selection_utils.dart';

part 'folders_event.dart';
part 'folders_state.dart';

class FoldersBloc extends Bloc<FoldersEvent, FoldersState> {
  final GetFolders getFolders;
  final AddFolder addFolder;
  final DeleteFolders deleteFolders;
  final UpdateFolder updateFolder;
  final PinFolders pinFolders;
  final GetNoteCount getNoteCount;

  FoldersBloc({
    required this.getFolders,
    required this.addFolder,
    required this.deleteFolders,
    required this.updateFolder,
    required this.pinFolders,
    required this.getNoteCount,
  }) : super(const FoldersInitial()) {
    on<LoadFolders>(_onLoadFolders);
    on<ToggleFolderSelection>(_onToggleFolderSelection);
    on<ClearSelection>(_onClearSelection);
    on<SelectAllFolders>(_onSelectAllFolders);
    on<TogglePinFoldersEvent>(_onTogglePinFolderEvent);
    on<AddFolderEvent>(_onAddFolder);
    on<DeleteFoldersEvent>(_onDeleteFolderEvent);
    on<EditFolderEvent>(_onEditFolderEvent);
  }

  Future<void> _onLoadFolders(
    LoadFolders event,
    Emitter<FoldersState> emit,
  ) async {
    emit(const FoldersLoading());
    await _reloadFolders(emit);
  }

  void _onToggleFolderSelection(
    ToggleFolderSelection event,
    Emitter<FoldersState> emit,
  ) {
    if (state is! FoldersLoaded) return;

    final FoldersLoaded current = state as FoldersLoaded;
    emit(
      current.copyWith(
        selectedIds: SelectionUtils.toggleItem(current.selectedIds, event.id),
      ),
    );
  }

  void _onClearSelection(ClearSelection event, Emitter<FoldersState> emit) {
    if (state is! FoldersLoaded) return;

    final FoldersLoaded current = state as FoldersLoaded;
    emit(current.copyWith(selectedIds: const <String>{}));
  }

  void _onSelectAllFolders(SelectAllFolders event, Emitter<FoldersState> emit) {
    if (state is! FoldersLoaded) return;

    final FoldersLoaded current = state as FoldersLoaded;
    final Set<String> allIds = current.folders.map((Folder e) => e.id).toSet();

    emit(current.copyWith(selectedIds: allIds));
  }

  Future<void> _onTogglePinFolderEvent(
    TogglePinFoldersEvent event,
    Emitter<FoldersState> emit,
  ) => _runMutation(() => pinFolders(event.ids, event.isPinned), emit);

  Future<void> _onAddFolder(
    AddFolderEvent event,
    Emitter<FoldersState> emit,
  ) async {
    final String trimmed = event.name.trim();
    if (trimmed.isEmpty) {
      return;
    }

    if (state is FoldersLoaded) {
      final FoldersLoaded current = state as FoldersLoaded;
      if (FolderUtils.isDuplicateName(current.folders, trimmed)) {
        return;
      }
    }

    await _runNameMutation(() => addFolder(trimmed), emit);
  }

  Future<void> _onDeleteFolderEvent(
    DeleteFoldersEvent event,
    Emitter<FoldersState> emit,
  ) => _runMutation(
    () => deleteFolders(event.ids, deleteNotes: event.deleteNotes),
    emit,
  );

  Future<void> _onEditFolderEvent(
    EditFolderEvent event,
    Emitter<FoldersState> emit,
  ) async {
    final String trimmed = event.folder.name.trim();
    if (trimmed.isEmpty) {
      return;
    }

    if (state is FoldersLoaded) {
      final FoldersLoaded current = state as FoldersLoaded;
      if (FolderUtils.isDuplicateName(
        current.folders,
        trimmed,
        excludeFolderId: event.folder.id,
      )) {
        return;
      }
    }

    await _runNameMutation(
      () => updateFolder(event.folder.copyWith(name: trimmed)),
      emit,
    );
  }

  Future<void> _runNameMutation(
    Future<Object?> Function() action,
    Emitter<FoldersState> emit,
  ) async {
    try {
      await action();
      await _reloadFolders(emit);
    } on DuplicateFolderNameException {
      if (state is! FoldersLoaded) {
        await _reloadFolders(emit);
      }
    } catch (e) {
      emit(FoldersError(e.toString()));
    }
  }

  Future<void> _runMutation(
    Future<Object?> Function() action,
    Emitter<FoldersState> emit,
  ) async {
    try {
      await action();
      await _reloadFolders(emit);
    } catch (e) {
      emit(FoldersError(e.toString()));
    }
  }

  Future<void> _reloadFolders(Emitter<FoldersState> emit) async {
    try {
      final (List<Folder> folders, int totalNoteCount) = await (
        getFolders(),
        getNoteCount(),
      ).wait;

      emit(FoldersLoaded(folders, totalNoteCount: totalNoteCount));
    } catch (e) {
      emit(FoldersError(e.toString()));
    }
  }
}
