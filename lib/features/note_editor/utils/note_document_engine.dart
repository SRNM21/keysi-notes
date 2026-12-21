import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/utils/rich_text_span_utils.dart';
import 'package:keysi_notes/features/note_editor/types/editor_selection_target.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

class NoteDocumentMutation extends Equatable {
  final NoteDocument document;
  final EditorSelectionTarget? selectionTarget;
  final bool didChange;
  final bool requiresControllerSync;

  const NoteDocumentMutation({
    required this.document,
    this.selectionTarget,
    this.didChange = true,
    this.requiresControllerSync = true,
  });

  const NoteDocumentMutation.unchanged(NoteDocument document)
    : this(document: document, didChange: false, requiresControllerSync: false);

  @override
  List<Object?> get props => <Object?>[
    document,
    selectionTarget,
    didChange,
    requiresControllerSync,
  ];
}

class NoteDocumentEngine {
  const NoteDocumentEngine._();

  static NoteDocumentMutation updateBlockText({
    required NoteDocument document,
    required String blockId,
    required String newText,
    required List<RichTextSpan> newSpans,
    required int cursorOffset,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock current = document.blocks[index];
    if (!current.isTextBlock) {
      return NoteDocumentMutation.unchanged(document);
    }

    final _SanitizedInput sanitized = _sanitizeLineBreaks(
      newText,
      newSpans,
      cursorOffset,
    );
    final String text = sanitized.text;
    final List<RichTextSpan> spans = sanitized.spans;
    final int cursor = sanitized.cursor;

    final bool shouldKeepMultiline =
        current.type == NoteBlockType.paragraph &&
        current.align == NoteTextAlign.left &&
        current.indentLevel == 0;

    if (!text.contains('\n') || shouldKeepMultiline) {
      if (current.text == text && listEquals(current.spans, spans)) {
        return NoteDocumentMutation.unchanged(document);
      }

      final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);
      updated[index] = current.copyWith(text: text, spans: spans);
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        requiresControllerSync: false,
      );
    }

    if (current.text.isEmpty && text == '\n') {
      final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);
      if (current.indentLevel > 0) {
        updated[index] = current.copyWith(
          text: '',
          spans: const <RichTextSpan>[],
          indentLevel: current.indentLevel - 1,
        );
      } else {
        updated[index] = current.copyWith(
          type: NoteBlockType.paragraph,
          text: '',
          spans: const <RichTextSpan>[],
          align: NoteTextAlign.left,
          indentLevel: 0,
          isChecked: false,
        );
      }
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: current.id,
          offset: 0,
        ),
      );
    }

    return _splitBlockOnNewlines(
      document: document,
      index: index,
      text: text,
      spans: spans,
      cursorOffset: cursor,
    );
  }

  static NoteDocumentMutation toggleInlineStyle({
    required NoteDocument document,
    required String blockId,
    required int start,
    required int end,
    required RichInlineAttribute attribute,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock block = document.blocks[index];
    if (!block.isTextBlock) {
      return NoteDocumentMutation.unchanged(document);
    }

    final int s = start.clamp(0, block.text.length);
    final int e = end.clamp(0, block.text.length);
    if (e <= s) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<RichTextSpan> nextSpans =
        RichTextSpanUtils.toggleAttributeInRange(
          spans: block.spans,
          textLength: block.text.length,
          start: s,
          end: e,
          attribute: attribute,
        );

    if (listEquals(nextSpans, block.spans)) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);
    updated[index] = block.copyWith(spans: nextSpans);
    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: EditorSelectionTarget.range(
        blockId: block.id,
        start: s,
        end: e,
      ),
    );
  }

  static NoteDocumentMutation toggleBlockType({
    required NoteDocument document,
    required String blockId,
    required int selectionStart,
    required int selectionEnd,
    required NoteBlockType targetType,
  }) {
    if (!targetType.isTextBlock) {
      return NoteDocumentMutation.unchanged(document);
    }

    final _IsolatedBlocks? isolated = _isolateLinesIfNeeded(
      document: document,
      blockId: blockId,
      selectionStart: selectionStart,
      selectionEnd: selectionEnd,
    );
    if (isolated == null) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(isolated.blocks);
    bool allMatch = true;
    for (int i = isolated.targetStartIndex; i <= isolated.targetEndIndex; i++) {
      if (updated[i].type != targetType) {
        allMatch = false;
        break;
      }
    }

    final NoteBlockType resolvedType = allMatch
        ? NoteBlockType.paragraph
        : targetType;

    for (int i = isolated.targetStartIndex; i <= isolated.targetEndIndex; i++) {
      final NoteBlock item = updated[i];
      updated[i] = item.copyWith(
        type: resolvedType,
        isChecked: resolvedType == NoteBlockType.checkbox
            ? item.isChecked
            : false,
      );
    }

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: isolated.selectionTarget,
    );
  }

  static NoteDocumentMutation setAlignment({
    required NoteDocument document,
    required String blockId,
    required int selectionStart,
    required int selectionEnd,
    required NoteTextAlign align,
  }) {
    final _IsolatedBlocks? isolated = _isolateLinesIfNeeded(
      document: document,
      blockId: blockId,
      selectionStart: selectionStart,
      selectionEnd: selectionEnd,
    );
    if (isolated == null) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(isolated.blocks);
    bool changed = isolated.didSplit;
    for (int i = isolated.targetStartIndex; i <= isolated.targetEndIndex; i++) {
      if (updated[i].align != align) {
        updated[i] = updated[i].copyWith(align: align);
        changed = true;
      }
    }

    if (!changed) {
      return NoteDocumentMutation.unchanged(document);
    }

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: isolated.selectionTarget,
    );
  }

  static NoteDocumentMutation adjustIndent({
    required NoteDocument document,
    required String blockId,
    required int selectionStart,
    required int selectionEnd,
    required int delta,
  }) {
    final _IsolatedBlocks? isolated = _isolateLinesIfNeeded(
      document: document,
      blockId: blockId,
      selectionStart: selectionStart,
      selectionEnd: selectionEnd,
    );
    if (isolated == null) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(isolated.blocks);
    bool changed = false;
    for (int i = isolated.targetStartIndex; i <= isolated.targetEndIndex; i++) {
      final int nextIndent = (updated[i].indentLevel + delta).clamp(
        0,
        AppDimensions.editorMaxIndentLevel,
      );
      if (nextIndent != updated[i].indentLevel) {
        updated[i] = updated[i].copyWith(indentLevel: nextIndent);
        changed = true;
      }
    }

    if (!changed) {
      return NoteDocumentMutation.unchanged(document);
    }

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: isolated.selectionTarget,
    );
  }

  static NoteDocumentMutation insertDivider({
    required NoteDocument document,
    required String blockId,
    required int selectionStart,
    required int selectionEnd,
  }) {
    return _insertStandaloneBlock(
      document: document,
      blockId: blockId,
      selectionStart: selectionStart,
      selectionEnd: selectionEnd,
      standaloneBlock: NoteBlock(type: NoteBlockType.divider),
      ensureTrailingParagraph: true,
    );
  }

  static NoteDocumentMutation insertImage({
    required NoteDocument document,
    String? blockId,
    int selectionStart = 0,
    int selectionEnd = 0,
    required String imageId,
    int? imageWidth,
    int? imageHeight,
  }) {
    return _insertStandaloneBlock(
      document: document,
      blockId: blockId,
      selectionStart: selectionStart,
      selectionEnd: selectionEnd,
      standaloneBlock: NoteBlock(
        type: NoteBlockType.image,
        imageId: imageId,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
      ),
      ensureTrailingParagraph: false,
    );
  }

  static NoteDocumentMutation _insertStandaloneBlock({
    required NoteDocument document,
    required String? blockId,
    required int selectionStart,
    required int selectionEnd,
    required NoteBlock standaloneBlock,
    required bool ensureTrailingParagraph,
  }) {
    final int index = blockId == null ? -1 : document.indexOfBlock(blockId);
    if (index == -1) {
      final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);
      final bool replacesTrailingEmpty =
          !ensureTrailingParagraph &&
          updated.isNotEmpty &&
          updated.last.isPlainDefaultParagraph &&
          updated.last.text.isEmpty;
      final bool replacesOnlyEmpty =
          updated.length == 1 &&
          updated.first.isPlainDefaultParagraph &&
          updated.first.text.isEmpty;

      if (replacesOnlyEmpty || replacesTrailingEmpty) {
        updated[updated.length - 1] = standaloneBlock;
      } else {
        updated.add(standaloneBlock);
      }

      if (ensureTrailingParagraph) {
        final NoteBlock trailing = NoteBlock();
        updated.add(trailing);
        return NoteDocumentMutation(
          document: NoteDocument(blocks: updated),
          selectionTarget: EditorSelectionTarget.collapsed(
            blockId: trailing.id,
            offset: 0,
          ),
        );
      }

      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: const EditorSelectionTarget.cleared(),
      );
    }

    final NoteBlock current = document.blocks[index];
    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);

    if (!current.isTextBlock) {
      if (ensureTrailingParagraph) {
        final NoteBlock trailing = NoteBlock();
        updated.insertAll(index + 1, <NoteBlock>[standaloneBlock, trailing]);
        return NoteDocumentMutation(
          document: NoteDocument(blocks: updated),
          selectionTarget: EditorSelectionTarget.collapsed(
            blockId: trailing.id,
            offset: 0,
          ),
        );
      }

      updated.insert(index + 1, standaloneBlock);
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: const EditorSelectionTarget.cleared(),
      );
    }

    final int s = selectionStart.clamp(0, current.text.length);
    final int e = selectionEnd.clamp(s, current.text.length);
    String beforeText = current.text.substring(0, s);
    String afterText = current.text.substring(e);
    List<RichTextSpan> beforeSpans = RichTextSpanUtils.slice(
      current.spans,
      0,
      s,
    );
    List<RichTextSpan> afterSpans = RichTextSpanUtils.slice(
      current.spans,
      e,
      current.text.length,
    );

    if (!ensureTrailingParagraph) {
      if (beforeText.endsWith('\n')) {
        beforeText = beforeText.substring(0, beforeText.length - 1);
        beforeSpans = RichTextSpanUtils.slice(
          beforeSpans,
          0,
          beforeText.length,
        );
      }
      if (afterText.startsWith('\n')) {
        final int afterLen = afterText.length;
        afterText = afterText.substring(1);
        afterSpans = RichTextSpanUtils.slice(afterSpans, 1, afterLen);
      }
    }

    final bool keepBefore =
        beforeText.isNotEmpty || current.type != NoteBlockType.paragraph;
    final bool includeTrailing =
        ensureTrailingParagraph || afterText.isNotEmpty;
    final NoteBlock? trailing = includeTrailing
        ? NoteBlock(text: afterText, spans: afterSpans)
        : null;

    if (!keepBefore) {
      updated[index] = standaloneBlock;
      if (trailing != null) {
        updated.insert(index + 1, trailing);
      }
    } else {
      updated[index] = current.copyWith(text: beforeText, spans: beforeSpans);
      if (trailing != null) {
        updated.insertAll(index + 1, <NoteBlock>[standaloneBlock, trailing]);
      } else {
        updated.insert(index + 1, standaloneBlock);
      }
    }

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: trailing != null
          ? EditorSelectionTarget.collapsed(blockId: trailing.id, offset: 0)
          : const EditorSelectionTarget.cleared(),
    );
  }

  static NoteDocumentMutation deleteDivider({
    required NoteDocument document,
    required String blockId,
  }) {
    return _deleteStandaloneBlock(
      document: document,
      blockId: blockId,
      expectedType: NoteBlockType.divider,
    );
  }

  static NoteDocumentMutation deleteImage({
    required NoteDocument document,
    required String blockId,
  }) {
    return _deleteStandaloneBlock(
      document: document,
      blockId: blockId,
      expectedType: NoteBlockType.image,
    );
  }

  static NoteDocumentMutation toggleImageSize({
    required NoteDocument document,
    required String blockId,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock block = document.blocks[index];
    if (!block.isImageBlock) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);
    updated[index] = block.copyWith(isImageMinimized: !block.isImageMinimized);

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      requiresControllerSync: false,
    );
  }

  static NoteDocumentMutation _deleteStandaloneBlock({
    required NoteDocument document,
    required String blockId,
    NoteBlockType? expectedType,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock targetBlock = document.blocks[index];
    if (targetBlock.isTextBlock) {
      return NoteDocumentMutation.unchanged(document);
    }
    if (expectedType != null && targetBlock.type != expectedType) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks)
      ..removeAt(index);
    if (updated.isEmpty) {
      final NoteBlock empty = NoteBlock();
      return NoteDocumentMutation(
        document: NoteDocument(blocks: <NoteBlock>[empty]),
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: empty.id,
          offset: 0,
        ),
      );
    }

    EditorSelectionTarget? target;
    if (index > 0 && updated[index - 1].isTextBlock) {
      final NoteBlock prev = updated[index - 1];
      target = EditorSelectionTarget.collapsed(
        blockId: prev.id,
        offset: prev.text.length,
      );
    } else if (index < updated.length && updated[index].isTextBlock) {
      target = EditorSelectionTarget.collapsed(
        blockId: updated[index].id,
        offset: 0,
      );
    }

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: target,
    );
  }

  static NoteDocumentMutation toggleCheckbox({
    required NoteDocument document,
    required String blockId,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock block = document.blocks[index];
    if (block.type != NoteBlockType.checkbox) {
      return NoteDocumentMutation.unchanged(document);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);
    updated[index] = block.copyWith(isChecked: !block.isChecked);

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      requiresControllerSync: false,
    );
  }

  static NoteDocumentMutation handleBackspaceAtStart({
    required NoteDocument document,
    required String blockId,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock current = document.blocks[index];
    if (!current.isTextBlock) {
      return _deleteStandaloneBlock(document: document, blockId: blockId);
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks);

    if (current.indentLevel > 0) {
      updated[index] = current.copyWith(indentLevel: current.indentLevel - 1);
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: current.id,
          offset: 0,
        ),
      );
    }

    if (current.type != NoteBlockType.paragraph) {
      updated[index] = current.copyWith(
        type: NoteBlockType.paragraph,
        isChecked: false,
      );
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: current.id,
          offset: 0,
        ),
      );
    }

    if (current.align != NoteTextAlign.left) {
      updated[index] = current.copyWith(align: NoteTextAlign.left);
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: current.id,
          offset: 0,
        ),
      );
    }

    if (index == 0) {
      return NoteDocumentMutation.unchanged(document);
    }

    final NoteBlock previous = updated[index - 1];
    if (!previous.isTextBlock) {
      updated.removeAt(index - 1);
      return NoteDocumentMutation(
        document: NoteDocument(blocks: updated),
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: current.id,
          offset: 0,
        ),
      );
    }

    final int mergeOffset = previous.text.length;
    final String mergedText = previous.text + current.text;
    final List<RichTextSpan> mergedSpans = RichTextSpanUtils.concat(
      first: previous.spans,
      firstLength: previous.text.length,
      second: current.spans,
      secondLength: current.text.length,
    );

    updated[index - 1] = previous.copyWith(
      text: mergedText,
      spans: mergedSpans,
    );
    updated.removeAt(index);

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: EditorSelectionTarget.collapsed(
        blockId: previous.id,
        offset: mergeOffset,
      ),
    );
  }

  static NoteDocumentMutation ensureTrailingTextBlock(NoteDocument document) {
    final NoteBlock last = document.blocks.last;
    if (last.isTextBlock) {
      return NoteDocumentMutation(
        document: document,
        selectionTarget: EditorSelectionTarget.collapsed(
          blockId: last.id,
          offset: last.text.length,
        ),
        didChange: false,
      );
    }

    final NoteBlock trailing = NoteBlock();
    return NoteDocumentMutation(
      document: NoteDocument(blocks: <NoteBlock>[...document.blocks, trailing]),
      selectionTarget: EditorSelectionTarget.collapsed(
        blockId: trailing.id,
        offset: 0,
      ),
    );
  }

  static NoteDocumentMutation _splitBlockOnNewlines({
    required NoteDocument document,
    required int index,
    required String text,
    required List<RichTextSpan> spans,
    required int cursorOffset,
  }) {
    final NoteBlock current = document.blocks[index];
    final List<_LineSlice> lines = _splitLines(text, spans);
    final List<NoteBlock> replacement = <NoteBlock>[];

    final NoteBlockType nextLineType = current.type.isHeading
        ? NoteBlockType.paragraph
        : current.type;
    final NoteTextAlign nextLineAlign = current.type.isHeading
        ? NoteTextAlign.left
        : current.align;
    final int nextLineIndent = current.type.isHeading ? 0 : current.indentLevel;

    for (int i = 0; i < lines.length; i++) {
      final _LineSlice line = lines[i];
      if (i == 0) {
        replacement.add(current.copyWith(text: line.text, spans: line.spans));
      } else {
        replacement.add(
          NoteBlock(
            type: nextLineType,
            text: line.text,
            spans: line.spans,
            align: nextLineAlign,
            indentLevel: nextLineIndent,
          ),
        );
      }
    }

    final int clampedCursor = cursorOffset.clamp(0, text.length);
    String focusBlockId = replacement.last.id;
    int focusOffset = replacement.last.text.length;

    for (int i = 0; i < lines.length; i++) {
      final _LineSlice line = lines[i];
      if (clampedCursor >= line.startOffset &&
          clampedCursor <= line.endOffset) {
        focusBlockId = replacement[i].id;
        focusOffset = clampedCursor - line.startOffset;
        break;
      }
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks)
      ..replaceRange(index, index + 1, replacement);

    return NoteDocumentMutation(
      document: NoteDocument(blocks: updated),
      selectionTarget: EditorSelectionTarget.collapsed(
        blockId: focusBlockId,
        offset: focusOffset,
      ),
    );
  }

  static _IsolatedBlocks? _isolateLinesIfNeeded({
    required NoteDocument document,
    required String blockId,
    required int selectionStart,
    required int selectionEnd,
  }) {
    final int index = document.indexOfBlock(blockId);
    if (index == -1) {
      return null;
    }

    final NoteBlock block = document.blocks[index];
    if (!block.isTextBlock) {
      return null;
    }

    final int clampedStart = selectionStart.clamp(0, block.text.length);
    final int clampedEnd = selectionEnd.clamp(clampedStart, block.text.length);

    if (!block.text.contains('\n')) {
      return _IsolatedBlocks(
        blocks: document.blocks,
        targetStartIndex: index,
        targetEndIndex: index,
        selectionTarget: EditorSelectionTarget.range(
          blockId: block.id,
          start: clampedStart,
          end: clampedEnd,
        ),
        didSplit: false,
      );
    }

    final List<_LineSlice> lines = _splitLines(block.text, block.spans);
    final int effectiveEnd =
        clampedEnd > clampedStart && block.text[clampedEnd - 1] == '\n'
        ? clampedEnd - 1
        : clampedEnd;

    int firstLine = 0;
    int lastLine = lines.length - 1;
    for (int i = 0; i < lines.length; i++) {
      if (clampedStart >= lines[i].startOffset &&
          clampedStart <= lines[i].endOffset) {
        firstLine = i;
        break;
      }
    }
    for (int i = firstLine; i < lines.length; i++) {
      if (effectiveEnd >= lines[i].startOffset &&
          effectiveEnd <= lines[i].endOffset) {
        lastLine = i;
        break;
      }
    }

    final List<NoteBlock> replacement = <NoteBlock>[];
    if (firstLine > 0) {
      final int beforeEnd = lines[firstLine - 1].endOffset;
      replacement.add(
        NoteBlock(
          type: block.type,
          text: block.text.substring(0, beforeEnd),
          spans: RichTextSpanUtils.slice(block.spans, 0, beforeEnd),
          align: block.align,
          indentLevel: block.indentLevel,
        ),
      );
    }

    final int targetStartInReplacement = replacement.length;
    for (int i = firstLine; i <= lastLine; i++) {
      final _LineSlice line = lines[i];
      replacement.add(
        i == lastLine
            ? block.copyWith(text: line.text, spans: line.spans)
            : NoteBlock(
                type: block.type,
                text: line.text,
                spans: line.spans,
                align: block.align,
                indentLevel: block.indentLevel,
              ),
      );
    }
    final int targetEndInReplacement = replacement.length - 1;

    if (lastLine < lines.length - 1) {
      final int afterStart = lines[lastLine + 1].startOffset;
      replacement.add(
        NoteBlock(
          type: block.type,
          text: block.text.substring(afterStart),
          spans: RichTextSpanUtils.slice(
            block.spans,
            afterStart,
            block.text.length,
          ),
          align: block.align,
          indentLevel: block.indentLevel,
        ),
      );
    }

    final List<NoteBlock> updated = List<NoteBlock>.from(document.blocks)
      ..replaceRange(index, index + 1, replacement);

    final NoteBlock focusBlock = replacement[targetEndInReplacement];
    final _LineSlice focusLine = lines[lastLine];
    final EditorSelectionTarget selectionTarget = firstLine == lastLine
        ? EditorSelectionTarget.range(
            blockId: focusBlock.id,
            start: (clampedStart - focusLine.startOffset).clamp(
              0,
              focusBlock.text.length,
            ),
            end: (clampedEnd - focusLine.startOffset).clamp(
              0,
              focusBlock.text.length,
            ),
          )
        : EditorSelectionTarget.collapsed(
            blockId: focusBlock.id,
            offset: (effectiveEnd - focusLine.startOffset).clamp(
              0,
              focusBlock.text.length,
            ),
          );

    return _IsolatedBlocks(
      blocks: updated,
      targetStartIndex: index + targetStartInReplacement,
      targetEndIndex: index + targetEndInReplacement,
      selectionTarget: selectionTarget,
      didSplit: true,
    );
  }

  static List<_LineSlice> _splitLines(String text, List<RichTextSpan> spans) {
    final List<_LineSlice> result = <_LineSlice>[];
    int lineStart = 0;

    for (int i = 0; i <= text.length; i++) {
      if (i == text.length || text[i] == '\n') {
        result.add(
          _LineSlice(
            startOffset: lineStart,
            endOffset: i,
            text: text.substring(lineStart, i),
            spans: RichTextSpanUtils.slice(spans, lineStart, i),
          ),
        );
        lineStart = i + 1;
      }
    }

    return result;
  }

  static _SanitizedInput _sanitizeLineBreaks(
    String text,
    List<RichTextSpan> spans,
    int cursorOffset,
  ) {
    if (!text.contains('\r')) {
      return _SanitizedInput(
        text: text,
        spans: RichTextSpanUtils.normalize(spans, text.length),
        cursor: cursorOffset.clamp(0, text.length),
      );
    }

    final StringBuffer buffer = StringBuffer();
    final List<int> indexMap = List<int>.filled(text.length + 1, 0);
    int outIndex = 0;

    for (int i = 0; i < text.length; i++) {
      indexMap[i] = outIndex;
      final String char = text[i];
      if (char == '\r') {
        if (i + 1 < text.length && text[i + 1] == '\n') {
          continue;
        }
        buffer.write('\n');
        outIndex++;
      } else {
        buffer.write(char);
        outIndex++;
      }
    }
    indexMap[text.length] = outIndex;

    final String normalizedText = buffer.toString();
    final List<RichTextSpan> mappedSpans = <RichTextSpan>[
      for (final RichTextSpan span in spans)
        RichTextSpan(
          start: indexMap[span.start.clamp(0, text.length)],
          end: indexMap[span.end.clamp(0, text.length)],
          style: span.style,
        ),
    ];

    return _SanitizedInput(
      text: normalizedText,
      spans: RichTextSpanUtils.normalize(mappedSpans, normalizedText.length),
      cursor: indexMap[cursorOffset.clamp(0, text.length)],
    );
  }
}

class _LineSlice {
  final int startOffset;
  final int endOffset;
  final String text;
  final List<RichTextSpan> spans;

  const _LineSlice({
    required this.startOffset,
    required this.endOffset,
    required this.text,
    required this.spans,
  });
}

class _IsolatedBlocks {
  final List<NoteBlock> blocks;
  final int targetStartIndex;
  final int targetEndIndex;
  final EditorSelectionTarget selectionTarget;
  final bool didSplit;

  const _IsolatedBlocks({
    required this.blocks,
    required this.targetStartIndex,
    required this.targetEndIndex,
    required this.selectionTarget,
    required this.didSplit,
  });
}

class _SanitizedInput {
  final String text;
  final List<RichTextSpan> spans;
  final int cursor;

  const _SanitizedInput({
    required this.text,
    required this.spans,
    required this.cursor,
  });
}
