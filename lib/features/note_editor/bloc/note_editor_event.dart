part of 'note_editor_bloc.dart';

sealed class NoteEditorEvent extends Equatable {
  const NoteEditorEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadNoteEvent extends NoteEditorEvent {
  final String? noteId;

  const LoadNoteEvent({this.noteId});

  @override
  List<Object?> get props => <Object?>[noteId];
}

final class TitleChangedEvent extends NoteEditorEvent {
  final String title;
  final bool isInsertion;
  final bool forceHistoryBoundary;

  const TitleChangedEvent(
    this.title, {
    this.isInsertion = true,
    this.forceHistoryBoundary = false,
  });

  @override
  List<Object?> get props => <Object?>[
    title,
    isInsertion,
    forceHistoryBoundary,
  ];
}

final class BlockTextChangedEvent extends NoteEditorEvent {
  final String blockId;
  final String text;
  final List<RichTextSpan> spans;
  final int cursorOffset;
  final bool isInsertion;
  final bool forceHistoryBoundary;

  const BlockTextChangedEvent({
    required this.blockId,
    required this.text,
    required this.spans,
    required this.cursorOffset,
    required this.isInsertion,
    this.forceHistoryBoundary = false,
  });

  @override
  List<Object?> get props => <Object?>[
    blockId,
    text,
    spans,
    cursorOffset,
    isInsertion,
    forceHistoryBoundary,
  ];
}

final class SelectionChangedEvent extends NoteEditorEvent {
  final String? blockId;
  final bool isTitleFocused;
  final int selectionStart;
  final int selectionEnd;
  final RichInlineStyle activeInlineStyle;

  const SelectionChangedEvent({
    this.blockId,
    this.isTitleFocused = false,
    this.selectionStart = 0,
    this.selectionEnd = 0,
    this.activeInlineStyle = RichInlineStyle.empty,
  });

  @override
  List<Object?> get props => <Object?>[
    blockId,
    isTitleFocused,
    selectionStart,
    selectionEnd,
    activeInlineStyle,
  ];
}

final class ToggleInlineStyleEvent extends NoteEditorEvent {
  final String blockId;
  final int start;
  final int end;
  final RichInlineAttribute attribute;

  const ToggleInlineStyleEvent({
    required this.blockId,
    required this.start,
    required this.end,
    required this.attribute,
  });

  @override
  List<Object?> get props => <Object?>[blockId, start, end, attribute];
}

final class ToggleBlockTypeEvent extends NoteEditorEvent {
  final String blockId;
  final int selectionStart;
  final int selectionEnd;
  final NoteBlockType targetType;

  const ToggleBlockTypeEvent({
    required this.blockId,
    required this.selectionStart,
    required this.selectionEnd,
    required this.targetType,
  });

  @override
  List<Object?> get props => <Object?>[
    blockId,
    selectionStart,
    selectionEnd,
    targetType,
  ];
}

final class SetBlockAlignmentEvent extends NoteEditorEvent {
  final String blockId;
  final int selectionStart;
  final int selectionEnd;
  final NoteTextAlign align;

  const SetBlockAlignmentEvent({
    required this.blockId,
    required this.selectionStart,
    required this.selectionEnd,
    required this.align,
  });

  @override
  List<Object?> get props => <Object?>[
    blockId,
    selectionStart,
    selectionEnd,
    align,
  ];
}

final class AdjustBlockIndentEvent extends NoteEditorEvent {
  final String blockId;
  final int selectionStart;
  final int selectionEnd;
  final int delta;

  const AdjustBlockIndentEvent({
    required this.blockId,
    required this.selectionStart,
    required this.selectionEnd,
    required this.delta,
  });

  @override
  List<Object?> get props => <Object?>[
    blockId,
    selectionStart,
    selectionEnd,
    delta,
  ];
}

final class InsertDividerEvent extends NoteEditorEvent {
  final String blockId;
  final int selectionStart;
  final int selectionEnd;

  const InsertDividerEvent({
    required this.blockId,
    required this.selectionStart,
    required this.selectionEnd,
  });

  @override
  List<Object?> get props => <Object?>[blockId, selectionStart, selectionEnd];
}

final class DeleteDividerEvent extends NoteEditorEvent {
  final String blockId;

  const DeleteDividerEvent(this.blockId);

  @override
  List<Object?> get props => <Object?>[blockId];
}

final class PickAndInsertImageEvent extends NoteEditorEvent {
  final String? blockId;
  final int selectionStart;
  final int selectionEnd;

  const PickAndInsertImageEvent({
    this.blockId,
    this.selectionStart = 0,
    this.selectionEnd = 0,
  });

  @override
  List<Object?> get props => <Object?>[blockId, selectionStart, selectionEnd];
}

final class DeleteImageEvent extends NoteEditorEvent {
  final String blockId;

  const DeleteImageEvent(this.blockId);

  @override
  List<Object?> get props => <Object?>[blockId];
}

final class ToggleImageSizeEvent extends NoteEditorEvent {
  final String blockId;

  const ToggleImageSizeEvent(this.blockId);

  @override
  List<Object?> get props => <Object?>[blockId];
}

final class ToggleCheckboxEvent extends NoteEditorEvent {
  final String blockId;

  const ToggleCheckboxEvent(this.blockId);

  @override
  List<Object?> get props => <Object?>[blockId];
}

final class BlockBackspaceAtStartEvent extends NoteEditorEvent {
  final String blockId;

  const BlockBackspaceAtStartEvent(this.blockId);

  @override
  List<Object?> get props => <Object?>[blockId];
}

final class FocusTrailingBlockEvent extends NoteEditorEvent {
  const FocusTrailingBlockEvent();
}

final class ToggleFormattingBarEvent extends NoteEditorEvent {
  final bool? expanded;

  const ToggleFormattingBarEvent({this.expanded});

  @override
  List<Object?> get props => <Object?>[expanded];
}

final class ResetFocusAndSelectionEvent extends NoteEditorEvent {
  const ResetFocusAndSelectionEvent();
}

final class UndoEvent extends NoteEditorEvent {
  const UndoEvent();
}

final class RedoEvent extends NoteEditorEvent {
  const RedoEvent();
}

final class AutoSaveRequestedEvent extends NoteEditorEvent {
  const AutoSaveRequestedEvent();
}

final class MoveNoteFolderEvent extends NoteEditorEvent {
  final String? folderId;

  const MoveNoteFolderEvent(this.folderId);

  @override
  List<Object?> get props => <Object?>[folderId];
}
