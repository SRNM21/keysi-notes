part of 'note_editor_bloc.dart';

class NoteEditorState extends Equatable {
  final NoteEditorStatus status;
  final String? id;
  final String? folderId;
  final String? folderName;
  final String title;
  final String content;
  final NoteType type;
  final List<ChecklistItem> checklistItems;
  final String? errorMessage;
  final DateTime updatedAt;
  final bool isPinned;
  final bool isPrivate;
  final bool isMoving;

  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.id,
    this.folderId,
    this.folderName,
    this.title = '',
    this.content = '',
    this.type = NoteType.text,
    this.checklistItems = const <ChecklistItem>[],
    this.errorMessage,
    this.isPinned = false,
    this.isPrivate = false,
    this.isMoving = false,
    required this.updatedAt,
  });

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    String? id,
    String? folderId,
    bool clearFolder = false,
    String? folderName,
    String? title,
    String? content,
    NoteType? type,
    List<ChecklistItem>? checklistItems,
    String? errorMessage,
    bool? isPinned,
    bool? isPrivate,
    bool? isMoving,
    DateTime? updatedAt,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      id: id ?? this.id,
      folderId: clearFolder ? null : (folderId ?? this.folderId),
      folderName: clearFolder ? null : (folderName ?? this.folderName),
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      checklistItems: checklistItems ?? this.checklistItems,
      errorMessage: errorMessage ?? this.errorMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      isPrivate: isPrivate ?? this.isPrivate,
      isMoving: isMoving ?? this.isMoving,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    id,
    folderId,
    folderName,
    title,
    content,
    type,
    checklistItems,
    errorMessage,
    updatedAt,
    isPinned,
    isPrivate,
    isMoving,
  ];
}
