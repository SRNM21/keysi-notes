part of 'note_editor_bloc.dart';

class NoteEditorState extends Equatable {
  final NoteEditorStatus status;
  final String? id;
  final String? folderId;
  final String? folderName;
  final String title;
  final NoteDocument document;
  final String? errorMessage;
  final DateTime updatedAt;
  final bool isPinned;
  final bool isPrivate;
  final bool isMoving;
  final bool isInsertingImage;
  final String? feedbackMessage;
  final int feedbackRevision;
  final int documentRevision;
  final EditorSelectionTarget? selectionTarget;
  final String? focusedBlockId;
  final bool isTitleFocused;
  final int selectionStart;
  final int selectionEnd;
  final RichInlineStyle activeInlineStyle;
  final bool isFormattingBarExpanded;
  final bool canUndo;
  final bool canRedo;

  NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.id,
    this.folderId,
    this.folderName,
    this.title = '',
    NoteDocument? document,
    this.errorMessage,
    this.isPinned = false,
    this.isPrivate = false,
    this.isMoving = false,
    this.isInsertingImage = false,
    this.feedbackMessage,
    this.feedbackRevision = 0,
    this.documentRevision = 0,
    this.selectionTarget,
    this.focusedBlockId,
    this.isTitleFocused = false,
    this.selectionStart = 0,
    this.selectionEnd = 0,
    this.activeInlineStyle = RichInlineStyle.empty,
    this.isFormattingBarExpanded = false,
    this.canUndo = false,
    this.canRedo = false,
    required this.updatedAt,
  }) : document = document ?? NoteDocument.empty();

  late final NoteBlock? activeBlock = focusedBlockId == null
      ? null
      : document.findBlock(focusedBlockId!);

  NoteBlockType get activeBlockType =>
      activeBlock?.type ?? NoteBlockType.paragraph;

  NoteTextAlign get activeAlignment => activeBlock?.align ?? NoteTextAlign.left;

  int get activeIndentLevel => activeBlock?.indentLevel ?? 0;

  bool get isBodyFormattingEnabled =>
      !isTitleFocused && activeBlock != null && activeBlock!.isTextBlock;

  bool get canInsertImage => !isInsertingImage;

  bool get canIndentIn =>
      isBodyFormattingEnabled &&
      activeIndentLevel < AppDimensions.editorMaxIndentLevel;

  bool get canIndentOut => isBodyFormattingEnabled && activeIndentLevel > 0;

  bool get hasActiveRichFormatting {
    final NoteBlockType blockType = activeBlockType;
    return !activeInlineStyle.isEmpty ||
        blockType.isHeading ||
        blockType == NoteBlockType.bulletList ||
        blockType == NoteBlockType.orderedList ||
        blockType == NoteBlockType.quote ||
        activeAlignment != NoteTextAlign.left ||
        activeIndentLevel > 0;
  }

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    String? id,
    String? folderId,
    bool clearFolder = false,
    String? folderName,
    String? title,
    NoteDocument? document,
    String? errorMessage,
    bool? isPinned,
    bool? isPrivate,
    bool? isMoving,
    bool? isInsertingImage,
    String? feedbackMessage,
    int? feedbackRevision,
    DateTime? updatedAt,
    int? documentRevision,
    EditorSelectionTarget? selectionTarget,
    bool clearSelectionTarget = false,
    String? focusedBlockId,
    bool clearFocusedBlock = false,
    bool? isTitleFocused,
    int? selectionStart,
    int? selectionEnd,
    RichInlineStyle? activeInlineStyle,
    bool? isFormattingBarExpanded,
    bool? canUndo,
    bool? canRedo,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      id: id ?? this.id,
      folderId: clearFolder ? null : (folderId ?? this.folderId),
      folderName: clearFolder ? null : (folderName ?? this.folderName),
      title: title ?? this.title,
      document: document ?? this.document,
      errorMessage: errorMessage ?? this.errorMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      isPrivate: isPrivate ?? this.isPrivate,
      isMoving: isMoving ?? this.isMoving,
      isInsertingImage: isInsertingImage ?? this.isInsertingImage,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      feedbackRevision: feedbackRevision ?? this.feedbackRevision,
      documentRevision: documentRevision ?? this.documentRevision,
      selectionTarget: clearSelectionTarget
          ? null
          : (selectionTarget ?? this.selectionTarget),
      focusedBlockId: clearFocusedBlock
          ? null
          : (focusedBlockId ?? this.focusedBlockId),
      isTitleFocused: isTitleFocused ?? this.isTitleFocused,
      selectionStart: selectionStart ?? this.selectionStart,
      selectionEnd: selectionEnd ?? this.selectionEnd,
      activeInlineStyle: activeInlineStyle ?? this.activeInlineStyle,
      isFormattingBarExpanded:
          isFormattingBarExpanded ?? this.isFormattingBarExpanded,
      canUndo: canUndo ?? this.canUndo,
      canRedo: canRedo ?? this.canRedo,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    id,
    folderId,
    folderName,
    title,
    document,
    errorMessage,
    updatedAt,
    isPinned,
    isPrivate,
    isMoving,
    isInsertingImage,
    feedbackMessage,
    feedbackRevision,
    documentRevision,
    selectionTarget,
    focusedBlockId,
    isTitleFocused,
    selectionStart,
    selectionEnd,
    activeInlineStyle,
    isFormattingBarExpanded,
    canUndo,
    canRedo,
  ];
}
