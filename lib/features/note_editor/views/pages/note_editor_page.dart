import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/folder_repository.dart';
import 'package:keysi_notes/core/contracts/image_picker_gateway.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/extensions/note_editor.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/usecases/index.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/services/note_save_service.dart';
import 'package:keysi_notes/features/note_editor/utils/rich_text_editing_controller.dart';
import 'package:keysi_notes/features/note_editor/views/components/note_image_lightbox.dart';
import 'package:keysi_notes/features/note_editor/views/layouts/note_editor_layout.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';
import 'package:keysi_notes/features/notes/domain/usecases/index.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/move_folder_sheet.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class NoteEditorPage extends StatelessWidget {
  final String? noteId;

  const NoteEditorPage({super.key, this.noteId});

  @override
  Widget build(BuildContext context) {
    return BlocLayout<NoteEditorBloc, NoteEditorState>(
      create: (BuildContext context) {
        final NoteRepository noteRepo = context.read<NoteRepository>();
        final FolderRepository folderRepo = context.read<FolderRepository>();
        final NoteMediaRepository? mediaRepo = context
            .readOrNull<NoteMediaRepository>();
        final ImagePickerGateway? imagePicker = context
            .readOrNull<ImagePickerGateway>();

        return NoteEditorBloc(
          getNote: GetNote(noteRepo),
          saveService: SaveService(
            addNote: AddNote(noteRepo),
            updateNote: UpdateNote(noteRepo),
            getNote: GetNote(noteRepo),
            noteMediaRepository: mediaRepo,
          ),
          moveNotes: MoveNotes(noteRepo),
          getFolder: GetFolder(folderRepo),
          imagePickerGateway: imagePicker,
          noteMediaRepository: mediaRepo,
        )..add(LoadNoteEvent(noteId: noteId));
      },
      listenWhen: (NoteEditorState previous, NoteEditorState current) =>
          previous.isMoving &&
          !current.isMoving &&
          current.status == NoteEditorStatus.saved,
      listener: (BuildContext context, NoteEditorState state) {
        final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
        if (notesBloc != null && !notesBloc.isClosed) {
          notesBloc.add(const LoadNotes());
        }

        final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();
        if (foldersBloc != null && !foldersBloc.isClosed) {
          foldersBloc.add(const LoadFolders());
        }
      },
      buildWhen: (_, _) => false,
      builder: (_, _) => const NoteEditorView(),
    );
  }
}

class NoteEditorView extends StatefulWidget {
  const NoteEditorView({super.key});

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  late final AppLifecycleListener _appLifecycleListener;
  late final TextEditingController _titleController;
  late final FocusNode _titleFocusNode;
  late final ScrollController _scrollController;

  final Map<String, RichTextEditingController> _blockControllers =
      <String, RichTextEditingController>{};
  final Map<String, FocusNode> _blockFocusNodes = <String, FocusNode>{};
  final Map<String, VoidCallback> _blockControllerListeners =
      <String, VoidCallback>{};
  final Map<String, VoidCallback> _blockFocusListeners =
      <String, VoidCallback>{};
  final Map<String, String> _lastDispatchedTexts = <String, String>{};

  String _lastDispatchedTitle = '';
  int _lastSyncedRevision = -1;
  int _lastShownFeedbackRevision = 0;
  String? _selectedBlockId;
  bool _isSyncingControllers = false;
  bool _isClosing = false;
  bool _wasKeyboardOpen = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.primaryFocus?.unfocus();

    _titleController = TextEditingController();
    _titleFocusNode = FocusNode()..addListener(_onTitleFocusChanged);
    _scrollController = ScrollController();

    _appLifecycleListener = AppLifecycleListener(
      onInactive: _requestAutoSave,
      onHide: _requestAutoSave,
    );

    final NoteEditorState initialState = context.noteEditorBloc.state;
    if (initialState.status == NoteEditorStatus.loaded ||
        initialState.status == NoteEditorStatus.saved) {
      _syncFromState(initialState);
    }
  }

  void _requestAutoSave() {
    if (mounted) {
      context.noteEditorBloc.add(const AutoSaveRequestedEvent());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (_wasKeyboardOpen && !isKeyboardOpen) {
      final NoteEditorBloc bloc = context.noteEditorBloc;
      if (!bloc.isClosed && bloc.state.isFormattingBarExpanded) {
        bloc.add(const ToggleFormattingBarEvent(expanded: false));
      }
    }
    _wasKeyboardOpen = isKeyboardOpen;
  }

  @override
  void dispose() {
    _clearControllerSelections();
    FocusManager.instance.primaryFocus?.unfocus();
    _appLifecycleListener.dispose();
    _titleFocusNode
      ..removeListener(_onTitleFocusChanged)
      ..dispose();
    _titleController.dispose();
    _scrollController.dispose();

    for (final MapEntry<String, RichTextEditingController> entry
        in _blockControllers.entries) {
      final VoidCallback? listener = _blockControllerListeners[entry.key];
      if (listener != null) {
        entry.value.removeListener(listener);
      }
      entry.value.dispose();
    }
    for (final MapEntry<String, FocusNode> entry in _blockFocusNodes.entries) {
      final VoidCallback? listener = _blockFocusListeners[entry.key];
      if (listener != null) {
        entry.value.removeListener(listener);
      }
      entry.value.dispose();
    }
    _blockControllers.clear();
    _blockFocusNodes.clear();
    _blockControllerListeners.clear();
    _blockFocusListeners.clear();
    super.dispose();
  }

  RichTextEditingController _controllerFor(NoteBlock block) {
    final RichTextEditingController? existing = _blockControllers[block.id];
    if (existing != null) {
      existing.syncChecked(block.isChecked);
      return existing;
    }

    final RichTextEditingController controller = RichTextEditingController(
      text: block.text,
      spans: block.spans,
      isChecked: block.isChecked,
    );
    void listener() => _onBlockControllerChanged(block.id);
    controller.addListener(listener);
    _blockControllers[block.id] = controller;
    _blockControllerListeners[block.id] = listener;
    _lastDispatchedTexts[block.id] = block.text;
    return controller;
  }

  FocusNode _focusNodeFor(NoteBlock block) {
    final FocusNode? existing = _blockFocusNodes[block.id];
    if (existing != null) {
      return existing;
    }

    final FocusNode node = FocusNode();
    void listener() => _onBlockFocusChanged(block.id);
    node.addListener(listener);
    _blockFocusNodes[block.id] = node;
    _blockFocusListeners[block.id] = listener;
    return node;
  }

  void _syncFromState(NoteEditorState state) {
    _lastSyncedRevision = state.documentRevision;
    _isSyncingControllers = true;

    try {
      final EditorSelectionTarget? target = state.selectionTarget;

      if (target != null && target.clearFocus) {
        _titleController.value = TextEditingValue(text: state.title);
      } else if (_titleController.text != state.title) {
        final TextSelection nextTitleSelection =
            target != null && target.focusTitle
            ? TextSelection.collapsed(
                offset: target.baseOffset.clamp(0, state.title.length),
              )
            : const TextSelection.collapsed(offset: -1);
        _titleController.value = TextEditingValue(
          text: state.title,
          selection: nextTitleSelection,
        );
      }
      _lastDispatchedTitle = state.title;

      final Set<String> activeBlockIds = <String>{};
      for (final NoteBlock block in state.document.blocks) {
        if (!block.isTextBlock) {
          continue;
        }
        activeBlockIds.add(block.id);
        final RichTextEditingController controller = _controllerFor(block);
        _focusNodeFor(block);

        TextSelection? targetSelection;
        if (target != null && target.clearFocus) {
          targetSelection = const TextSelection.collapsed(offset: -1);
        } else if (target != null && target.blockId == block.id) {
          targetSelection = TextSelection(
            baseOffset: target.baseOffset.clamp(0, block.text.length),
            extentOffset: target.extentOffset.clamp(0, block.text.length),
          );
        }

        controller.applyProgrammaticState(
          text: block.text,
          spans: block.spans,
          isChecked: block.isChecked,
          selection: targetSelection,
        );
        _lastDispatchedTexts[block.id] = block.text;
      }

      if (_selectedBlockId != null &&
          state.document.findBlock(_selectedBlockId!) == null) {
        _selectedBlockId = null;
      }

      final List<String> staleIds = _blockControllers.keys
          .where((String id) => !activeBlockIds.contains(id))
          .toList();

      if (staleIds.isNotEmpty || target != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          _disposeStaleBlocks(staleIds);
          if (target != null) {
            _applySelectionTarget(target);
          }
        });
      }
    } finally {
      _isSyncingControllers = false;
    }
  }

  void _disposeStaleBlocks(List<String> staleIds) {
    final Set<String> currentIds = context.noteEditorBloc.state.document.blocks
        .map((NoteBlock b) => b.id)
        .toSet();

    for (final String id in staleIds) {
      if (currentIds.contains(id)) {
        continue;
      }
      final RichTextEditingController? controller = _blockControllers.remove(
        id,
      );
      final VoidCallback? controllerListener = _blockControllerListeners.remove(
        id,
      );
      if (controller != null) {
        if (controllerListener != null) {
          controller.removeListener(controllerListener);
        }
        controller.dispose();
      }

      final FocusNode? node = _blockFocusNodes.remove(id);
      final VoidCallback? focusListener = _blockFocusListeners.remove(id);
      if (node != null) {
        if (focusListener != null) {
          node.removeListener(focusListener);
        }
        node.dispose();
      }
      _lastDispatchedTexts.remove(id);
    }
  }

  void _applySelectionTarget(EditorSelectionTarget target) {
    if (target.clearFocus) {
      _clearControllerSelections();
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    if (target.focusTitle) {
      _titleFocusNode.requestFocus();
      final int offset = target.baseOffset.clamp(
        0,
        _titleController.text.length,
      );
      _titleController.selection = TextSelection.collapsed(offset: offset);
      return;
    }

    final String? blockId = target.blockId;
    if (blockId == null) {
      return;
    }

    final FocusNode? node = _blockFocusNodes[blockId];
    final RichTextEditingController? controller = _blockControllers[blockId];
    if (node == null || controller == null) {
      return;
    }

    if (!node.hasFocus) {
      node.requestFocus();
    }

    final int maxLen = controller.text.length;
    final TextSelection desired = TextSelection(
      baseOffset: target.baseOffset.clamp(0, maxLen),
      extentOffset: target.extentOffset.clamp(0, maxLen),
    );
    if (controller.selection != desired) {
      _isSyncingControllers = true;
      try {
        controller.selection = desired;
      } finally {
        _isSyncingControllers = false;
      }
    }
  }

  void _onTitleFocusChanged() {
    if (_isSyncingControllers || !mounted) {
      return;
    }

    if (_titleFocusNode.hasFocus) {
      _clearStandaloneSelection();
      context.noteEditorBloc.add(
        const SelectionChangedEvent(isTitleFocused: true),
      );
    } else {
      _clearTitleSelection();
    }
  }

  void _onBlockFocusChanged(String blockId) {
    if (_isSyncingControllers || !mounted) {
      return;
    }

    final FocusNode? node = _blockFocusNodes[blockId];
    final RichTextEditingController? controller = _blockControllers[blockId];
    if (node == null || controller == null) {
      return;
    }

    if (node.hasFocus) {
      _clearStandaloneSelection();
      final TextSelection selection = controller.selection;
      final int start = selection.isValid ? selection.start : 0;
      final int end = selection.isValid ? selection.end : 0;
      context.noteEditorBloc.add(
        SelectionChangedEvent(
          blockId: blockId,
          selectionStart: start,
          selectionEnd: end,
          activeInlineStyle: controller.typingStyle,
        ),
      );
    } else {
      controller.clearSelection();
    }
  }

  void _onBlockControllerChanged(String blockId) {
    if (_isSyncingControllers || !mounted) {
      return;
    }

    final FocusNode? node = _blockFocusNodes[blockId];
    final RichTextEditingController? controller = _blockControllers[blockId];
    if (node == null || controller == null || !node.hasFocus) {
      return;
    }

    if (controller.isProgrammaticUpdate) {
      return;
    }

    final TextSelection selection = controller.selection;
    if (!selection.isValid) {
      return;
    }

    context.noteEditorBloc.add(
      SelectionChangedEvent(
        blockId: blockId,
        selectionStart: selection.start,
        selectionEnd: selection.end,
        activeInlineStyle: controller.typingStyle,
      ),
    );
  }

  void _onTitleChanged(String text) {
    if (_isSyncingControllers) {
      return;
    }

    final String prev = _lastDispatchedTitle;
    _lastDispatchedTitle = text;
    final bool isInsertion = text.length >= prev.length;
    final bool forceBoundary =
        (text.length - prev.length).abs() > 1 ||
        (isInsertion && text.endsWith(' '));

    context.noteEditorBloc.add(
      TitleChangedEvent(
        text,
        isInsertion: isInsertion,
        forceHistoryBoundary: forceBoundary,
      ),
    );
  }

  void _onTitleSubmitted() {
    final List<NoteBlock> blocks = context.noteEditorBloc.state.document.blocks;
    for (final NoteBlock block in blocks) {
      if (block.isTextBlock) {
        final FocusNode? node = _blockFocusNodes[block.id];
        final RichTextEditingController? controller =
            _blockControllers[block.id];
        node?.requestFocus();
        if (controller != null) {
          controller.selection = const TextSelection.collapsed(offset: 0);
        }
        return;
      }
    }
    context.noteEditorBloc.add(const FocusTrailingBlockEvent());
  }

  void _onBlockTextChanged(String blockId, String text) {
    if (_isSyncingControllers) {
      return;
    }

    final RichTextEditingController? controller = _blockControllers[blockId];
    if (controller == null) {
      return;
    }

    final String prev = _lastDispatchedTexts[blockId] ?? '';
    _lastDispatchedTexts[blockId] = text;

    final bool isInsertion = text.length >= prev.length;
    final bool forceBoundary =
        (text.length - prev.length).abs() > 1 ||
        (isInsertion && text.endsWith(' '));
    final int cursor = controller.selection.isValid
        ? controller.selection.baseOffset
        : text.length;

    context.noteEditorBloc.add(
      BlockTextChangedEvent(
        blockId: blockId,
        text: text,
        spans: controller.spans,
        cursorOffset: cursor,
        isInsertion: isInsertion,
        forceHistoryBoundary: forceBoundary,
      ),
    );
  }

  KeyEventResult _onBlockKeyEvent(
    String blockId,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      final RichTextEditingController? controller = _blockControllers[blockId];
      if (controller != null &&
          controller.selection.isValid &&
          controller.selection.isCollapsed &&
          controller.selection.baseOffset == 0) {
        context.noteEditorBloc.add(BlockBackspaceAtStartEvent(blockId));
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  (String blockId, int start, int end)? _activeBodySelection() {
    final NoteEditorState state = context.noteEditorBloc.state;
    final String? blockId = state.focusedBlockId;
    if (blockId == null || state.isTitleFocused) {
      return null;
    }

    final RichTextEditingController? controller = _blockControllers[blockId];
    if (controller == null) {
      return (blockId, state.selectionStart, state.selectionEnd);
    }

    final TextSelection sel = controller.selection;
    if (sel.isValid) {
      return (blockId, sel.start, sel.end);
    }
    return (blockId, state.selectionStart, state.selectionEnd);
  }

  void _onToggleInlineStyle(RichInlineAttribute attribute) {
    final (String blockId, int start, int end)? active = _activeBodySelection();
    if (active == null) {
      return;
    }

    final (String id, int selStart, int selEnd) = active;
    if (selEnd <= selStart) {
      final RichTextEditingController? controller = _blockControllers[id];
      final RichInlineStyle nextStyle = context
          .noteEditorBloc
          .state
          .activeInlineStyle
          .toggled(attribute);
      if (controller != null) {
        controller.typingStyle = nextStyle;
      }
    }

    context.noteEditorBloc.add(
      ToggleInlineStyleEvent(
        blockId: id,
        start: selStart,
        end: selEnd,
        attribute: attribute,
      ),
    );
  }

  void _onToggleBlockType(NoteBlockType targetType) {
    final (String blockId, int start, int end)? active = _activeBodySelection();
    if (active == null) {
      return;
    }

    final (String id, int selStart, int selEnd) = active;
    context.noteEditorBloc.add(
      ToggleBlockTypeEvent(
        blockId: id,
        selectionStart: selStart,
        selectionEnd: selEnd,
        targetType: targetType,
      ),
    );
  }

  void _onSetAlignment(NoteTextAlign align) {
    final (String blockId, int start, int end)? active = _activeBodySelection();
    if (active == null) {
      return;
    }

    final (String id, int selStart, int selEnd) = active;
    context.noteEditorBloc.add(
      SetBlockAlignmentEvent(
        blockId: id,
        selectionStart: selStart,
        selectionEnd: selEnd,
        align: align,
      ),
    );
  }

  void _onAdjustIndent(int delta) {
    final (String blockId, int start, int end)? active = _activeBodySelection();
    if (active == null) {
      return;
    }

    final (String id, int selStart, int selEnd) = active;
    context.noteEditorBloc.add(
      AdjustBlockIndentEvent(
        blockId: id,
        selectionStart: selStart,
        selectionEnd: selEnd,
        delta: delta,
      ),
    );
  }

  void _onInsertDivider() {
    final (String blockId, int start, int end)? active = _activeBodySelection();
    if (active == null) {
      return;
    }

    final (String id, int selStart, int selEnd) = active;
    context.noteEditorBloc.add(
      InsertDividerEvent(
        blockId: id,
        selectionStart: selStart,
        selectionEnd: selEnd,
      ),
    );
  }

  void _onInsertImage() {
    _clearStandaloneSelection();
    final (String blockId, int start, int end)? active = _activeBodySelection();
    context.noteEditorBloc.add(
      PickAndInsertImageEvent(
        blockId: active?.$1,
        selectionStart: active?.$2 ?? 0,
        selectionEnd: active?.$3 ?? 0,
      ),
    );
  }

  void _onSelectStandaloneBlock(String blockId) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _selectedBlockId = _selectedBlockId == blockId ? null : blockId;
    });
  }

  void _onDeleteDivider(String blockId) {
    setState(() {
      _selectedBlockId = null;
    });
    context.noteEditorBloc.add(DeleteDividerEvent(blockId));
  }

  void _onViewImage(String blockId, String mediaId) {
    unawaited(
      NoteImageLightbox.show(
        context,
        mediaId: mediaId,
        onDelete: () => _onDeleteImage(blockId),
      ),
    );
  }

  void _onDeleteImage(String blockId) {
    setState(() {
      _selectedBlockId = null;
    });
    context.noteEditorBloc.add(DeleteImageEvent(blockId));
  }

  void _onToggleImageSize(String blockId) {
    context.noteEditorBloc.add(ToggleImageSizeEvent(blockId));
  }

  void _clearStandaloneSelection() {
    if (_selectedBlockId != null) {
      setState(() {
        _selectedBlockId = null;
      });
    }
  }

  void _clearTitleSelection() {
    if (!_titleController.selection.isValid &&
        !_titleController.value.isComposingRangeValid) {
      return;
    }
    _isSyncingControllers = true;
    try {
      _titleController.value = TextEditingValue(text: _titleController.text);
    } finally {
      _isSyncingControllers = false;
    }
  }

  void _clearControllerSelections() {
    _isSyncingControllers = true;
    try {
      _titleController.value = TextEditingValue(text: _titleController.text);
      for (final RichTextEditingController controller
          in _blockControllers.values) {
        controller.clearSelection();
      }
    } finally {
      _isSyncingControllers = false;
    }
  }

  void _resetAllFocusAndSelection({bool dispatchEvent = true}) {
    _selectedBlockId = null;
    _clearControllerSelections();
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(
      SystemChannels.textInput.invokeMethod<void>(
        AppStrings.textInputHideChannelMethod,
      ),
    );
    if (dispatchEvent && mounted) {
      context.noteEditorBloc.add(const ResetFocusAndSelectionEvent());
    }
  }

  void _onUndo() {
    context.noteEditorBloc.add(const UndoEvent());
  }

  void _onRedo() {
    context.noteEditorBloc.add(const RedoEvent());
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _onUndo,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): _onUndo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): _onRedo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): _onRedo,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true):
            _onRedo,
      },
      child: BlocConsumer<NoteEditorBloc, NoteEditorState>(
        listenWhen: (NoteEditorState previous, NoteEditorState current) =>
            previous.documentRevision != current.documentRevision ||
            previous.activeInlineStyle != current.activeInlineStyle ||
            previous.feedbackRevision != current.feedbackRevision,
        listener: (BuildContext context, NoteEditorState state) {
          if (state.feedbackRevision != _lastShownFeedbackRevision &&
              state.feedbackMessage != null) {
            _lastShownFeedbackRevision = state.feedbackRevision;
            Messenger.showSnackBar(
              content: Flexible(child: Text(state.feedbackMessage!)),
              isError: true,
            );
          }
          if (state.documentRevision != _lastSyncedRevision) {
            _syncFromState(state);
          } else if (state.focusedBlockId != null) {
            final RichTextEditingController? controller =
                _blockControllers[state.focusedBlockId!];
            if (controller != null &&
                controller.selection.isValid &&
                controller.selection.isCollapsed) {
              controller.typingStyle = state.activeInlineStyle;
            }
          }
        },
        buildWhen: (NoteEditorState previous, NoteEditorState current) =>
            previous.status != current.status ||
            previous.errorMessage != current.errorMessage,
        builder: (BuildContext context, NoteEditorState state) {
          return NoteEditorLayout(
            state: state,
            titleController: _titleController,
            titleFocusNode: _titleFocusNode,
            scrollController: _scrollController,
            selectedBlockId: _selectedBlockId,
            controllerFor: _controllerFor,
            focusNodeFor: _focusNodeFor,
            onBack: () => _handleOnPopInvokedWithResult(false, null),
            onMove: () => _showMoveFolderSheet(context),
            onUndo: _onUndo,
            onRedo: _onRedo,
            onTitleChanged: _onTitleChanged,
            onTitleSubmitted: _onTitleSubmitted,
            onBlockTextChanged: _onBlockTextChanged,
            onBlockKeyEvent: _onBlockKeyEvent,
            onToggleCheckbox: (String blockId) =>
                context.noteEditorBloc.add(ToggleCheckboxEvent(blockId)),
            onSelectStandaloneBlock: _onSelectStandaloneBlock,
            onDeleteDivider: _onDeleteDivider,
            onToggleImageSize: _onToggleImageSize,
            onViewImage: _onViewImage,
            onDeleteImage: _onDeleteImage,
            onTapEmptyCanvas: () {
              if (!mounted) {
                return;
              }
              _clearStandaloneSelection();
              context.noteEditorBloc.add(const FocusTrailingBlockEvent());
            },
            onToggleInlineStyle: _onToggleInlineStyle,
            onToggleBlockType: _onToggleBlockType,
            onSetAlignment: _onSetAlignment,
            onAdjustIndent: _onAdjustIndent,
            onInsertDivider: _onInsertDivider,
            onInsertImage: _onInsertImage,
            onToggleFormattingBar: () =>
                context.noteEditorBloc.add(const ToggleFormattingBarEvent()),
            onPopInvokedWithResult: _handleOnPopInvokedWithResult,
          );
        },
      ),
    );
  }

  void _showMoveFolderSheet(BuildContext context) {
    _resetAllFocusAndSelection();
    final NoteEditorBloc editorBloc = context.noteEditorBloc;
    MoveFolderSheet.show(
      context: context,
      onFolderSelected: (String? folderId) {
        editorBloc.add(MoveNoteFolderEvent(folderId));
      },
    );
  }

  void _handleOnPopInvokedWithResult(bool didPop, Object? result) {
    if (didPop || _isClosing) {
      return;
    }
    _isClosing = true;
    unawaited(_saveAndClose());
  }

  Future<void> _saveAndClose() async {
    _resetAllFocusAndSelection(dispatchEvent: false);

    final NoteEditorBloc editorBloc = context.noteEditorBloc;
    final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
    final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();

    editorBloc.cancelDebounce();
    final NoteEditorState snapshot = editorBloc.state;

    try {
      await editorBloc.saveSnapshot(snapshot);
      await editorBloc.cleanupOrphanedMedia();
    } catch (_) {}

    if (notesBloc != null && !notesBloc.isClosed) {
      notesBloc.add(const LoadNotes());
    }
    if (foldersBloc != null && !foldersBloc.isClosed) {
      foldersBloc.add(const LoadFolders());
    }

    if (mounted) {
      NavigationUtils.pop(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusManager.instance.primaryFocus?.unfocus();
      });
    }
  }
}
