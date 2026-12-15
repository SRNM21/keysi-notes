part of 'note_editor_bloc.dart';

sealed class NoteEditorEvent extends Equatable {
  const NoteEditorEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadNoteEvent extends NoteEditorEvent {
  final String? noteId;
  final NoteType noteType;

  const LoadNoteEvent({this.noteId, required this.noteType});

  @override
  List<Object?> get props => <Object?>[noteId, noteType];
}

final class TitleChangedEvent extends NoteEditorEvent {
  final String title;

  const TitleChangedEvent(this.title);

  @override
  List<Object?> get props => <Object?>[title];
}

final class ContentChangedEvent extends NoteEditorEvent {
  final String content;

  const ContentChangedEvent(this.content);

  @override
  List<Object?> get props => <Object?>[content];
}

final class ChecklistItemAddedEvent extends NoteEditorEvent {
  final int index;
  final String text;

  const ChecklistItemAddedEvent({required this.index, this.text = ''});

  @override
  List<Object?> get props => <Object?>[index, text];
}

final class ChecklistItemUpdatedEvent extends NoteEditorEvent {
  final String id;
  final String text;

  const ChecklistItemUpdatedEvent({required this.id, required this.text});

  @override
  List<Object?> get props => <Object?>[id, text];
}

final class ChecklistItemRemovedEvent extends NoteEditorEvent {
  final String id;

  const ChecklistItemRemovedEvent(this.id);

  @override
  List<Object?> get props => <Object?>[id];
}

final class ChecklistItemToggledEvent extends NoteEditorEvent {
  final String id;

  const ChecklistItemToggledEvent(this.id);

  @override
  List<Object?> get props => <Object?>[id];
}

final class AutoSaveRequestedEvent extends NoteEditorEvent {
  const AutoSaveRequestedEvent();
}

final class ChecklistItemSplitEvent extends NoteEditorEvent {
  final String id;
  final List<String> lines;

  const ChecklistItemSplitEvent({required this.id, required this.lines});

  @override
  List<Object?> get props => <Object?>[id, lines];
}

final class MoveNoteFolderEvent extends NoteEditorEvent {
  final String? folderId;

  const MoveNoteFolderEvent(this.folderId);

  @override
  List<Object?> get props => <Object?>[folderId];
}
