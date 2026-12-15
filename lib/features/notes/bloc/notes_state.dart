part of 'notes_bloc.dart';

@immutable
sealed class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => <Object?>[];
}

final class NotesInitial extends NotesState {
  const NotesInitial();
}

final class NotesLoading extends NotesState {
  const NotesLoading();
}

final class NotesLoaded extends NotesState {
  static final Expando<List<Note>> _filteredNotesCache = Expando<List<Note>>();

  final List<Note> notes;
  final Set<String> selectedIds;
  final String? selectedFolderId;
  final String searchQuery;

  const NotesLoaded(
    this.notes, {
    this.selectedIds = const <String>{},
    this.selectedFolderId,
    this.searchQuery = '',
  });

  bool get isSelectionMode => selectedIds.isNotEmpty;

  List<Note> get filteredNotes =>
      _filteredNotesCache[this] ??= NoteUtils.filter(
        notes: notes,
        folderId: selectedFolderId,
        query: searchQuery,
      );

  bool get allSelectedPinned => SelectionUtils.areAllSelectedMatching<Note>(
    items: notes,
    selectedIds: selectedIds,
    idSelector: (Note note) => note.id,
    predicate: (Note note) => note.isPinned,
  );

  NotesLoaded copyWith({
    List<Note>? notes,
    Set<String>? selectedIds,
    String? selectedFolderId,
    bool clearSelectedFolder = false,
    String? searchQuery,
  }) {
    return NotesLoaded(
      notes ?? this.notes,
      selectedIds: selectedIds ?? this.selectedIds,
      selectedFolderId: clearSelectedFolder
          ? null
          : (selectedFolderId ?? this.selectedFolderId),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    notes,
    selectedIds,
    selectedFolderId,
    searchQuery,
  ];
}

final class NotesEmpty extends NotesState {
  const NotesEmpty();
}

final class NotesError extends NotesState {
  final String message;

  const NotesError(this.message);

  @override
  List<Object?> get props => <Object?>[message];
}
