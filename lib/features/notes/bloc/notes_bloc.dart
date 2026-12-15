import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/utils/selection_utils.dart';

part 'notes_event.dart';
part 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final GetPublicNotes getPublicNotes;
  final DeleteNotes deleteNotes;
  final PinNotes pinNotes;
  final MoveNotes moveNotes;
  final HideNotes hideNotes;

  String? _selectedFolderId;
  String _searchQuery = '';

  NotesBloc({
    required this.getPublicNotes,
    required this.deleteNotes,
    required this.pinNotes,
    required this.moveNotes,
    required this.hideNotes,
  }) : super(const NotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<DeleteNotesEvent>(_onDeleteNotes);
    on<TogglePinNotesEvent>(_onPinNotes);
    on<ToggleNoteSelection>(_onToggleSelection);
    on<ClearSelection>(_onClearSelection);
    on<SelectAllNotes>(_onSelectAll);
    on<SelectNotesFolder>(_onSelectFolder);
    on<SearchNotes>(_onSearchNotes);
    on<MoveNotesEvent>(_onMoveNotes);
    on<HideNotesEvent>(_onHideNotes);
  }

  Future<void> _onLoadNotes(LoadNotes event, Emitter<NotesState> emit) async {
    if (state is NotesInitial) {
      emit(const NotesLoading());
    }

    try {
      final List<Note> notes = NoteUtils.sort(await getPublicNotes());

      if (notes.isEmpty) {
        emit(const NotesEmpty());
      } else {
        emit(
          NotesLoaded(
            notes,
            selectedFolderId: _selectedFolderId,
            searchQuery: _searchQuery,
          ),
        );
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  void _onToggleSelection(ToggleNoteSelection event, Emitter<NotesState> emit) {
    if (state is! NotesLoaded) return;

    final NotesLoaded current = state as NotesLoaded;
    emit(
      current.copyWith(
        selectedIds: SelectionUtils.toggleItem(current.selectedIds, event.id),
      ),
    );
  }

  void _onClearSelection(ClearSelection event, Emitter<NotesState> emit) {
    if (state is! NotesLoaded) return;

    final NotesLoaded current = state as NotesLoaded;
    emit(current.copyWith(selectedIds: const <String>{}));
  }

  void _onSelectAll(SelectAllNotes event, Emitter<NotesState> emit) {
    if (state is! NotesLoaded) return;

    final NotesLoaded current = state as NotesLoaded;
    final String folderFilter =
        event.folderId ?? current.selectedFolderId ?? AppStrings.allFolderId;

    final Set<String> currentFolderIds = current.notes
        .where(
          (Note note) =>
              folderFilter == AppStrings.allFolderId ||
              note.folderId == folderFilter,
        )
        .map((Note note) => note.id)
        .toSet();

    if (currentFolderIds.isEmpty) {
      return;
    }

    emit(
      current.copyWith(
        selectedIds: SelectionUtils.toggleAll(
          current.selectedIds,
          currentFolderIds,
        ),
      ),
    );
  }

  void _onSelectFolder(SelectNotesFolder event, Emitter<NotesState> emit) {
    _selectedFolderId = event.folderId;

    if (state is! NotesLoaded) return;

    final NotesLoaded current = state as NotesLoaded;
    if (current.selectedFolderId == event.folderId) return;

    emit(
      current.copyWith(
        selectedFolderId: event.folderId,
        clearSelectedFolder: event.folderId == null,
      ),
    );
  }

  void _onSearchNotes(SearchNotes event, Emitter<NotesState> emit) {
    final String normalizedQuery = event.query.trim();
    _searchQuery = normalizedQuery;

    if (state is! NotesLoaded) return;

    final NotesLoaded current = state as NotesLoaded;
    if (current.searchQuery == normalizedQuery) return;

    emit(current.copyWith(searchQuery: normalizedQuery));
  }

  Future<void> _onDeleteNotes(
    DeleteNotesEvent event,
    Emitter<NotesState> emit,
  ) => _runMutation(() => deleteNotes(event.ids), emit);

  Future<void> _onPinNotes(
    TogglePinNotesEvent event,
    Emitter<NotesState> emit,
  ) => _runMutation(() => pinNotes(event.ids, event.isPinned), emit);

  Future<void> _onHideNotes(HideNotesEvent event, Emitter<NotesState> emit) =>
      _runMutation(() => hideNotes(event.ids), emit);

  Future<void> _onMoveNotes(MoveNotesEvent event, Emitter<NotesState> emit) =>
      _runMutation(
        () => moveNotes(noteIds: event.ids, folderId: event.folderId),
        emit,
      );

  Future<void> _runMutation(
    Future<void> Function() action,
    Emitter<NotesState> emit,
  ) async {
    try {
      await action();
      add(const LoadNotes());
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }
}
