import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/extensions/note_editor.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/utils/list_field_helpers.dart';
import 'package:keysi_notes/features/note_editor/views/components/list_item.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';

class ListField extends StatefulWidget {
  final NoteEditorState state;

  const ListField({super.key, required this.state});

  @override
  State<ListField> createState() => _ListFieldState();
}

class _ListFieldState extends State<ListField> {
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};

  int? _pendingFocusIndex;
  int? _pendingFocusOffset;
  String? _removedId;

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers.values) {
      controller.dispose();
    }
    for (final FocusNode node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.state.checklistItems.forEach(_ensureItem);
    if (_removedId != null || _pendingFocusIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handlePendingFocus(),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppStyle.s18),
      itemCount: widget.state.checklistItems.length,
      itemBuilder: (BuildContext context, int index) {
        final ChecklistItem item = widget.state.checklistItems[index];

        return ListItem(
          key: ValueKey<String>(item.id),
          item: item,
          controller: _controllers[item.id]!,
          focusNode: _focusNodes[item.id]!,
          onToggle: () => _onToggle(item.id),
          onChanged: (String text) => _onTextChanged(index, item.id, text),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onKeyEvent(index, item.id, node, event),
        );
      },
    );
  }

  void _ensureItem(ChecklistItem item) {
    _controllers[item.id] ??= TextEditingController(text: item.text);
    _focusNodes[item.id] ??= FocusNode();
  }

  void _onToggle(String id) {
    context.noteEditorBloc.add(ChecklistItemToggledEvent(id));
  }

  void _onTextChanged(int index, String id, String text) {
    if (text.contains('\n') || text.contains('\r')) {
      _handlePaste(index, id, text);
    } else {
      context.noteEditorBloc.add(ChecklistItemUpdatedEvent(id: id, text: text));
    }
  }

  KeyEventResult _onKeyEvent(
    int index,
    String id,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.enter) {
      _handleEnter(index, id);
      return KeyEventResult.handled;
    }

    final TextEditingController controller = _controllers[id]!;
    if (event.logicalKey == LogicalKeyboardKey.backspace &&
        ListFieldHelpers.isCursorAtStart(controller)) {
      _handleBackspace(index, id);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _handleEnter(int index, String id) {
    final TextEditingController controller = _controllers[id]!;
    final String before = ListFieldHelpers.textBeforeCursor(controller);
    final String after = ListFieldHelpers.textAfterCursor(controller);

    if (before.isEmpty && after.isNotEmpty) {
      context.noteEditorBloc.add(ChecklistItemAddedEvent(index: index - 1));
      _pendingFocusIndex = index;
    } else {
      context.noteEditorBloc.add(
        ChecklistItemSplitEvent(id: id, lines: <String>[before, after]),
      );
      _pendingFocusIndex = index + 1;
    }
    _pendingFocusOffset = 0;
  }

  void _handleBackspace(int index, String id) {
    final int totalItems = widget.state.checklistItems.length;
    if (totalItems == 1) return;

    final TextEditingController currentController = _controllers[id]!;
    final String currentText = currentController.text;

    if (index == 0) {
      if (currentText.isEmpty) {
        _scheduleRemove(id, pendingFocusIndex: 0, pendingFocusOffset: 0);
        context.noteEditorBloc.add(ChecklistItemRemovedEvent(id));
      }
      return;
    }

    final String previousId = widget.state.checklistItems[index - 1].id;
    final TextEditingController previousController = _controllers[previousId]!;
    final String previousText = previousController.text;
    final int cursorAfterMerge = previousText.length;

    if (currentText.isNotEmpty) {
      context.noteEditorBloc.add(
        ChecklistItemUpdatedEvent(
          id: previousId,
          text: previousText + currentText,
        ),
      );
    }

    _scheduleRemove(
      id,
      pendingFocusIndex: index - 1,
      pendingFocusOffset: cursorAfterMerge,
    );
    context.noteEditorBloc.add(ChecklistItemRemovedEvent(id));
  }

  void _handlePaste(int index, String id, String text) {
    final int cursorPosition = _controllers[id]!.selection.baseOffset;
    final PasteSplitResult result = ListFieldHelpers.parsePaste(
      text,
      cursorPosition,
    );

    _pendingFocusIndex = index + result.focusLine;
    _pendingFocusOffset = result.focusOffset;

    context.noteEditorBloc.add(
      ChecklistItemSplitEvent(id: id, lines: result.lines),
    );
  }

  void _scheduleRemove(
    String id, {
    required int pendingFocusIndex,
    required int pendingFocusOffset,
  }) {
    _removedId = id;
    _pendingFocusIndex = pendingFocusIndex;
    _pendingFocusOffset = pendingFocusOffset;
  }

  void _handlePendingFocus() {
    if (!mounted) return;

    if (_removedId != null) {
      _controllers.remove(_removedId!)?.dispose();
      _focusNodes.remove(_removedId!)?.dispose();
      _removedId = null;
    }

    if (_pendingFocusIndex != null) {
      final int targetIndex = _pendingFocusIndex!;
      _pendingFocusIndex = null;

      if (targetIndex >= 0 &&
          targetIndex < widget.state.checklistItems.length) {
        final ChecklistItem target = widget.state.checklistItems[targetIndex];
        final FocusNode? node = _focusNodes[target.id];
        final TextEditingController? controller = _controllers[target.id];

        node?.requestFocus();
        controller?.selection = TextSelection.collapsed(
          offset: _pendingFocusOffset ?? controller.text.length,
        );
      }

      _pendingFocusOffset = null;
    }
  }
}
