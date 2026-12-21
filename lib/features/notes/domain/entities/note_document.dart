import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';

class NoteDocument extends Equatable {
  final List<NoteBlock> blocks;

  NoteDocument({required List<NoteBlock> blocks})
    : blocks = List<NoteBlock>.unmodifiable(
        blocks.isEmpty ? <NoteBlock>[NoteBlock()] : blocks,
      );

  factory NoteDocument.empty() =>
      NoteDocument(blocks: <NoteBlock>[NoteBlock()]);

  late final String plainText = _computePlainText();

  late final int characterCount = plainText.characters.length;

  late final int imageCount = _computeImageCount();

  late final Set<String> referencedImageIds = _computeReferencedImageIds();

  late final bool hasMeaningfulContent = _computeHasMeaningfulContent();

  late final Map<String, int> _blockIndexById = <String, int>{
    for (int i = 0; i < blocks.length; i++) blocks[i].id: i,
  };

  late final List<int> _orderedListNumbers = _computeOrderedListNumbers();

  bool get isPlainSingleParagraph =>
      blocks.length == 1 && blocks.first.isPlainDefaultParagraph;

  int indexOfBlock(String blockId) => _blockIndexById[blockId] ?? -1;

  NoteBlock? findBlock(String blockId) {
    final int index = indexOfBlock(blockId);
    return index == -1 ? null : blocks[index];
  }

  int orderedListNumberFor(int index) {
    if (index < 0 || index >= blocks.length) {
      return 1;
    }

    return _orderedListNumbers[index];
  }

  List<int> _computeOrderedListNumbers() {
    final List<int> numbers = List<int>.filled(blocks.length, 1);
    final Map<int, int> countsByIndent = <int, int>{};

    for (int i = 0; i < blocks.length; i++) {
      final NoteBlock block = blocks[i];
      if (block.type != NoteBlockType.orderedList) {
        countsByIndent.clear();
        continue;
      }

      countsByIndent.removeWhere((int level, _) => level > block.indentLevel);
      final int nextCount = (countsByIndent[block.indentLevel] ?? 0) + 1;
      countsByIndent[block.indentLevel] = nextCount;
      numbers[i] = nextCount;
    }

    return numbers;
  }

  bool contentEquals(NoteDocument other) {
    if (identical(this, other)) {
      return true;
    }
    if (blocks.length != other.blocks.length) {
      return false;
    }
    for (int i = 0; i < blocks.length; i++) {
      final NoteBlock a = blocks[i];
      final NoteBlock b = other.blocks[i];
      if (a.type != b.type ||
          a.text != b.text ||
          a.align != b.align ||
          a.indentLevel != b.indentLevel ||
          a.isChecked != b.isChecked ||
          a.imageId != b.imageId ||
          a.imageWidth != b.imageWidth ||
          a.imageHeight != b.imageHeight ||
          a.isImageMinimized != b.isImageMinimized ||
          a.spans.length != b.spans.length) {
        return false;
      }
      for (int s = 0; s < a.spans.length; s++) {
        if (a.spans[s] != b.spans[s]) {
          return false;
        }
      }
    }
    return true;
  }

  String _computePlainText() {
    if (blocks.length == 1) {
      final NoteBlock first = blocks.first;
      return first.isTextBlock ? first.text : '';
    }

    final List<String> lines = <String>[];
    for (final NoteBlock block in blocks) {
      if (block.isTextBlock) {
        lines.add(block.text);
      }
    }
    return lines.join('\n');
  }

  int _computeImageCount() {
    int count = 0;
    for (final NoteBlock block in blocks) {
      if (block.isImageBlock) {
        count++;
      }
    }
    return count;
  }

  Set<String> _computeReferencedImageIds() {
    final Set<String> ids = <String>{};
    for (final NoteBlock block in blocks) {
      if (block.isImageBlock) {
        ids.add(block.imageId!);
      }
    }
    return Set<String>.unmodifiable(ids);
  }

  bool _computeHasMeaningfulContent() {
    for (final NoteBlock block in blocks) {
      if (block.type == NoteBlockType.divider || block.isImageBlock) {
        return true;
      }
      if (block.text.trim().isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  @override
  List<Object?> get props => <Object?>[blocks];
}
