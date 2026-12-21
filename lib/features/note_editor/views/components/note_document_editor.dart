import 'package:flutter/material.dart';
import 'package:keysi_notes/features/note_editor/data/editor_theme.dart';
import 'package:keysi_notes/features/note_editor/utils/rich_text_editing_controller.dart';
import 'package:keysi_notes/features/note_editor/views/components/divider_block_tile.dart';
import 'package:keysi_notes/features/note_editor/views/components/image_block_tile.dart';
import 'package:keysi_notes/features/note_editor/views/components/note_block_tile.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';

class NoteDocumentEditor extends StatelessWidget {
  final NoteDocument document;
  final String? selectedBlockId;
  final RichTextEditingController Function(NoteBlock block) controllerFor;
  final FocusNode Function(NoteBlock block) focusNodeFor;
  final void Function(String blockId, String text) onBlockTextChanged;
  final KeyEventResult Function(String blockId, FocusNode node, KeyEvent event)
  onBlockKeyEvent;
  final ValueChanged<String> onToggleCheckbox;
  final ValueChanged<String> onSelectStandaloneBlock;
  final ValueChanged<String> onDeleteDivider;
  final ValueChanged<String> onToggleImageSize;
  final void Function(String blockId, String mediaId) onViewImage;
  final ValueChanged<String> onDeleteImage;

  const NoteDocumentEditor({
    super.key,
    required this.document,
    required this.selectedBlockId,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBlockTextChanged,
    required this.onBlockKeyEvent,
    required this.onToggleCheckbox,
    required this.onSelectStandaloneBlock,
    required this.onDeleteDivider,
    required this.onToggleImageSize,
    required this.onViewImage,
    required this.onDeleteImage,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSingleEmptyParagraph =
        document.blocks.length == 1 &&
        document.blocks.first.type == NoteBlockType.paragraph;

    return Theme(
      data: NoteEditorTheme.apply(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < document.blocks.length; i++)
            _NoteDocumentBlockItem(
              key: ValueKey<String>(document.blocks[i].id),
              block: document.blocks[i],
              orderedNumber:
                  document.blocks[i].type == NoteBlockType.orderedList
                  ? document.orderedListNumberFor(i)
                  : 1,
              showEmptyPlaceholder: i == 0 && isSingleEmptyParagraph,
              isSelected: selectedBlockId == document.blocks[i].id,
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
        ],
      ),
    );
  }
}

class _NoteDocumentBlockItem extends StatelessWidget {
  final NoteBlock block;
  final int orderedNumber;
  final bool showEmptyPlaceholder;
  final bool isSelected;
  final RichTextEditingController Function(NoteBlock block) controllerFor;
  final FocusNode Function(NoteBlock block) focusNodeFor;
  final void Function(String blockId, String text) onBlockTextChanged;
  final KeyEventResult Function(String blockId, FocusNode node, KeyEvent event)
  onBlockKeyEvent;
  final ValueChanged<String> onToggleCheckbox;
  final ValueChanged<String> onSelectStandaloneBlock;
  final ValueChanged<String> onDeleteDivider;
  final ValueChanged<String> onToggleImageSize;
  final void Function(String blockId, String mediaId) onViewImage;
  final ValueChanged<String> onDeleteImage;

  const _NoteDocumentBlockItem({
    super.key,
    required this.block,
    required this.orderedNumber,
    required this.showEmptyPlaceholder,
    required this.isSelected,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBlockTextChanged,
    required this.onBlockKeyEvent,
    required this.onToggleCheckbox,
    required this.onSelectStandaloneBlock,
    required this.onDeleteDivider,
    required this.onToggleImageSize,
    required this.onViewImage,
    required this.onDeleteImage,
  });

  @override
  Widget build(BuildContext context) {
    if (block.type == NoteBlockType.divider) {
      return DividerBlockTile(
        isSelected: isSelected,
        onSelect: () => onSelectStandaloneBlock(block.id),
        onDelete: () => onDeleteDivider(block.id),
      );
    }

    if (block.isImageBlock) {
      return ImageBlockTile(
        block: block,
        isSelected: isSelected,
        onSelect: () => onSelectStandaloneBlock(block.id),
        onToggleSize: () => onToggleImageSize(block.id),
        onViewFullScreen: () => onViewImage(block.id, block.imageId!),
        onDelete: () => onDeleteImage(block.id),
      );
    }

    return NoteBlockTile(
      block: block,
      orderedNumber: orderedNumber,
      showEmptyPlaceholder: showEmptyPlaceholder,
      controller: controllerFor(block),
      focusNode: focusNodeFor(block),
      onChanged: (String text) => onBlockTextChanged(block.id, text),
      onKeyEvent: (FocusNode node, KeyEvent event) =>
          onBlockKeyEvent(block.id, node, event),
      onToggleCheckbox: () => onToggleCheckbox(block.id),
    );
  }
}
