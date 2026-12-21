import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/utils/rich_text_editing_controller.dart';
import 'package:keysi_notes/features/note_editor/views/components/editor_formatting_toolbar.dart';
import 'package:keysi_notes/features/note_editor/views/components/editor_header.dart';
import 'package:keysi_notes/features/note_editor/views/components/note_document_editor.dart';
import 'package:keysi_notes/features/note_editor/views/components/status.dart';
import 'package:keysi_notes/features/note_editor/views/components/title_field.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';

class NoteEditorLayout extends StatelessWidget {
  final NoteEditorState state;
  final TextEditingController titleController;
  final FocusNode titleFocusNode;
  final ScrollController scrollController;
  final String? selectedBlockId;
  final RichTextEditingController Function(NoteBlock block) controllerFor;
  final FocusNode Function(NoteBlock block) focusNodeFor;
  final VoidCallback onBack;
  final VoidCallback onMove;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onTitleSubmitted;
  final void Function(String blockId, String text) onBlockTextChanged;
  final KeyEventResult Function(String blockId, FocusNode node, KeyEvent event)
  onBlockKeyEvent;
  final ValueChanged<String> onToggleCheckbox;
  final ValueChanged<String> onSelectStandaloneBlock;
  final ValueChanged<String> onDeleteDivider;
  final ValueChanged<String> onToggleImageSize;
  final void Function(String blockId, String mediaId) onViewImage;
  final ValueChanged<String> onDeleteImage;
  final VoidCallback onTapEmptyCanvas;
  final ValueChanged<RichInlineAttribute> onToggleInlineStyle;
  final ValueChanged<NoteBlockType> onToggleBlockType;
  final ValueChanged<NoteTextAlign> onSetAlignment;
  final ValueChanged<int> onAdjustIndent;
  final VoidCallback onInsertDivider;
  final VoidCallback onInsertImage;
  final VoidCallback onToggleFormattingBar;
  final PopInvokedWithResultCallback<Object?> onPopInvokedWithResult;

  const NoteEditorLayout({
    super.key,
    required this.state,
    required this.titleController,
    required this.titleFocusNode,
    required this.scrollController,
    required this.selectedBlockId,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBack,
    required this.onMove,
    required this.onUndo,
    required this.onRedo,
    required this.onTitleChanged,
    required this.onTitleSubmitted,
    required this.onBlockTextChanged,
    required this.onBlockKeyEvent,
    required this.onToggleCheckbox,
    required this.onSelectStandaloneBlock,
    required this.onDeleteDivider,
    required this.onToggleImageSize,
    required this.onViewImage,
    required this.onDeleteImage,
    required this.onTapEmptyCanvas,
    required this.onToggleInlineStyle,
    required this.onToggleBlockType,
    required this.onSetAlignment,
    required this.onAdjustIndent,
    required this.onInsertDivider,
    required this.onInsertImage,
    required this.onToggleFormattingBar,
    required this.onPopInvokedWithResult,
  });

  @override
  Widget build(BuildContext context) {
    final bool isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bool isEditorReady =
        state.status == NoteEditorStatus.loaded ||
        state.status == NoteEditorStatus.saved;

    return Scaffold(
      body: SafeArea(
        bottom: !isKeyboardOpen,
        child: PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: onPopInvokedWithResult,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              EditorHeader(
                onBack: onBack,
                onMove: onMove,
                onUndo: onUndo,
                onRedo: onRedo,
              ),
              Expanded(
                child: _NoteEditorBody(
                  state: state,
                  titleController: titleController,
                  titleFocusNode: titleFocusNode,
                  scrollController: scrollController,
                  selectedBlockId: selectedBlockId,
                  controllerFor: controllerFor,
                  focusNodeFor: focusNodeFor,
                  onTitleChanged: onTitleChanged,
                  onTitleSubmitted: onTitleSubmitted,
                  onBlockTextChanged: onBlockTextChanged,
                  onBlockKeyEvent: onBlockKeyEvent,
                  onToggleCheckbox: onToggleCheckbox,
                  onSelectStandaloneBlock: onSelectStandaloneBlock,
                  onDeleteDivider: onDeleteDivider,
                  onToggleImageSize: onToggleImageSize,
                  onViewImage: onViewImage,
                  onDeleteImage: onDeleteImage,
                  onTapEmptyCanvas: onTapEmptyCanvas,
                ),
              ),
              if (isKeyboardOpen && isEditorReady)
                BlocBuilder<NoteEditorBloc, NoteEditorState>(
                  buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
                      prev.isBodyFormattingEnabled !=
                          curr.isBodyFormattingEnabled ||
                      prev.activeBlockType != curr.activeBlockType ||
                      prev.activeAlignment != curr.activeAlignment ||
                      prev.activeIndentLevel != curr.activeIndentLevel ||
                      prev.activeInlineStyle != curr.activeInlineStyle ||
                      prev.isFormattingBarExpanded !=
                          curr.isFormattingBarExpanded ||
                      prev.isInsertingImage != curr.isInsertingImage,
                  builder:
                      (BuildContext context, NoteEditorState editorState) =>
                          EditorFormattingToolbar(
                            state: editorState,
                            onToggleInlineStyle: onToggleInlineStyle,
                            onToggleBlockType: onToggleBlockType,
                            onSetAlignment: onSetAlignment,
                            onAdjustIndent: onAdjustIndent,
                            onInsertDivider: onInsertDivider,
                            onInsertImage: onInsertImage,
                            onToggleExpanded: onToggleFormattingBar,
                          ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteEditorBody extends StatelessWidget {
  final NoteEditorState state;
  final TextEditingController titleController;
  final FocusNode titleFocusNode;
  final ScrollController scrollController;
  final String? selectedBlockId;
  final RichTextEditingController Function(NoteBlock block) controllerFor;
  final FocusNode Function(NoteBlock block) focusNodeFor;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onTitleSubmitted;
  final void Function(String blockId, String text) onBlockTextChanged;
  final KeyEventResult Function(String blockId, FocusNode node, KeyEvent event)
  onBlockKeyEvent;
  final ValueChanged<String> onToggleCheckbox;
  final ValueChanged<String> onSelectStandaloneBlock;
  final ValueChanged<String> onDeleteDivider;
  final ValueChanged<String> onToggleImageSize;
  final void Function(String blockId, String mediaId) onViewImage;
  final ValueChanged<String> onDeleteImage;
  final VoidCallback onTapEmptyCanvas;

  const _NoteEditorBody({
    required this.state,
    required this.titleController,
    required this.titleFocusNode,
    required this.scrollController,
    required this.selectedBlockId,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onTitleChanged,
    required this.onTitleSubmitted,
    required this.onBlockTextChanged,
    required this.onBlockKeyEvent,
    required this.onToggleCheckbox,
    required this.onSelectStandaloneBlock,
    required this.onDeleteDivider,
    required this.onToggleImageSize,
    required this.onViewImage,
    required this.onDeleteImage,
    required this.onTapEmptyCanvas,
  });

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      NoteEditorStatus.initial => const SizedBox.shrink(),
      NoteEditorStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      NoteEditorStatus.loaded || NoteEditorStatus.saved => _NoteEditorSheet(
        titleController: titleController,
        titleFocusNode: titleFocusNode,
        scrollController: scrollController,
        selectedBlockId: selectedBlockId,
        controllerFor: controllerFor,
        focusNodeFor: focusNodeFor,
        onTitleChanged: onTitleChanged,
        onTitleSubmitted: onTitleSubmitted,
        onBlockTextChanged: onBlockTextChanged,
        onBlockKeyEvent: onBlockKeyEvent,
        onToggleCheckbox: onToggleCheckbox,
        onSelectStandaloneBlock: onSelectStandaloneBlock,
        onDeleteDivider: onDeleteDivider,
        onToggleImageSize: onToggleImageSize,
        onViewImage: onViewImage,
        onDeleteImage: onDeleteImage,
        onTapEmptyCanvas: onTapEmptyCanvas,
      ),
      NoteEditorStatus.error => Center(
        child: Text(AppStrings.errorPrefix(state.errorMessage ?? '')),
      ),
    };
  }
}

class _NoteEditorSheet extends StatelessWidget {
  final TextEditingController titleController;
  final FocusNode titleFocusNode;
  final ScrollController scrollController;
  final String? selectedBlockId;
  final RichTextEditingController Function(NoteBlock block) controllerFor;
  final FocusNode Function(NoteBlock block) focusNodeFor;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onTitleSubmitted;
  final void Function(String blockId, String text) onBlockTextChanged;
  final KeyEventResult Function(String blockId, FocusNode node, KeyEvent event)
  onBlockKeyEvent;
  final ValueChanged<String> onToggleCheckbox;
  final ValueChanged<String> onSelectStandaloneBlock;
  final ValueChanged<String> onDeleteDivider;
  final ValueChanged<String> onToggleImageSize;
  final void Function(String blockId, String mediaId) onViewImage;
  final ValueChanged<String> onDeleteImage;
  final VoidCallback onTapEmptyCanvas;

  const _NoteEditorSheet({
    required this.titleController,
    required this.titleFocusNode,
    required this.scrollController,
    required this.selectedBlockId,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onTitleChanged,
    required this.onTitleSubmitted,
    required this.onBlockTextChanged,
    required this.onBlockKeyEvent,
    required this.onToggleCheckbox,
    required this.onSelectStandaloneBlock,
    required this.onDeleteDivider,
    required this.onToggleImageSize,
    required this.onViewImage,
    required this.onDeleteImage,
    required this.onTapEmptyCanvas,
  });

  @override
  Widget build(BuildContext context) {
    return KeysiSheetSurface(
      margin: const EdgeInsets.only(top: AppStyle.s2),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTapEmptyCanvas,
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(
            AppStyle.s5,
            AppStyle.s5,
            AppStyle.s5,
            AppStyle.s12,
          ),
          child: Column(
            spacing: AppStyle.s4,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TitleField(
                controller: titleController,
                focusNode: titleFocusNode,
                onChanged: onTitleChanged,
                onSubmitted: onTitleSubmitted,
              ),
              BlocBuilder<NoteEditorBloc, NoteEditorState>(
                buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
                    prev.updatedAt != curr.updatedAt ||
                    prev.document != curr.document,
                builder: (BuildContext context, NoteEditorState editorState) =>
                    Status(state: editorState),
              ),
              BlocBuilder<NoteEditorBloc, NoteEditorState>(
                buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
                    prev.document != curr.document,
                builder: (BuildContext context, NoteEditorState editorState) =>
                    NoteDocumentEditor(
                      document: editorState.document,
                      selectedBlockId: selectedBlockId,
                      controllerFor: controllerFor,
                      focusNodeFor: focusNodeFor,
                      onBlockTextChanged: onBlockTextChanged,
                      onBlockKeyEvent: onBlockKeyEvent,
                      onToggleCheckbox: onToggleCheckbox,
                      onSelectStandaloneBlock: onSelectStandaloneBlock,
                      onDeleteDivider: onDeleteDivider,
                      onToggleImageSize: onToggleImageSize,
                      onViewImage: onViewImage,
                      onDeleteImage: onDeleteImage,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
