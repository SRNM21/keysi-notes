part of 'notes_bloc.dart';

@immutable
sealed class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadNotes extends NotesEvent {
  const LoadNotes();
}

final class ToggleNoteSelection extends NotesEvent {
  final String id;

  const ToggleNoteSelection(this.id);

  @override
  List<Object?> get props => <Object?>[id];
}

final class ClearSelection extends NotesEvent {
  const ClearSelection();
}

final class SelectAllNotes extends NotesEvent {
  final String? folderId;

  const SelectAllNotes([this.folderId]);

  @override
  List<Object?> get props => <Object?>[folderId];
}

final class SelectNotesFolder extends NotesEvent {
  final String? folderId;

  const SelectNotesFolder(this.folderId);

  @override
  List<Object?> get props => <Object?>[folderId];
}

final class SearchNotes extends NotesEvent {
  final String query;

  const SearchNotes(this.query);

  @override
  List<Object?> get props => <Object?>[query];
}

final class TogglePinNotesEvent extends NotesEvent {
  final List<String> ids;
  final bool isPinned;

  const TogglePinNotesEvent(this.ids, this.isPinned);

  @override
  List<Object?> get props => <Object?>[ids, isPinned];
}

final class DeleteNotesEvent extends NotesEvent {
  final List<String> ids;

  const DeleteNotesEvent(this.ids);

  @override
  List<Object?> get props => <Object?>[ids];
}

final class HideNotesEvent extends NotesEvent {
  final List<String> ids;

  const HideNotesEvent(this.ids);

  @override
  List<Object?> get props => <Object?>[ids];
}

final class MoveNotesEvent extends NotesEvent {
  final List<String> ids;
  final String? folderId;

  const MoveNotesEvent(this.ids, this.folderId);

  @override
  List<Object?> get props => <Object?>[ids, folderId];
}
