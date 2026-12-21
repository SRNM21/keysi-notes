import 'dart:collection';
import 'dart:convert';

import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/rich_text_span_utils.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

class NoteDocumentCodec {
  const NoteDocumentCodec._();

  static final LinkedHashMap<String, NoteDocument> _decodeCache =
      LinkedHashMap<String, NoteDocument>();
  static final Map<String, NoteBlockType> _blockTypeByName =
      <String, NoteBlockType>{
        for (final NoteBlockType type in NoteBlockType.values) type.name: type,
      };
  static final Map<String, NoteTextAlign> _alignByName =
      <String, NoteTextAlign>{
        for (final NoteTextAlign align in NoteTextAlign.values)
          align.name: align,
      };
  static const String _docVersionToken = '"${AppStrings.docVersionKey}"';
  static const String _imageIdToken = '"${AppStrings.docBlockImageIdKey}"';
  static const int _asciiWhitespaceMax = 0x20;
  static const int _openBraceCodeUnit = 0x7B;

  static NoteDocument decode(String rawContent) {
    if (rawContent.isEmpty) {
      return NoteDocument.empty();
    }

    final NoteDocument? cached = _decodeCache.remove(rawContent);
    if (cached != null) {
      _decodeCache[rawContent] = cached;
      return cached;
    }

    final NoteDocument document = _parseRaw(rawContent);

    if (_decodeCache.length >= AppDimensions.docCacheMaxEntries) {
      _decodeCache.remove(_decodeCache.keys.first);
    }
    _decodeCache[rawContent] = document;
    return document;
  }

  static String encode(NoteDocument document) {
    if (document.isPlainSingleParagraph) {
      final String text = document.blocks.first.text;
      if (!_looksLikeEncodedDocument(text)) {
        return text;
      }
    }

    final Map<String, Object?> payload = <String, Object?>{
      AppStrings.docVersionKey: AppDimensions.editorDocSchemaVersion,
      AppStrings.docBlocksKey: document.blocks.map(_encodeBlock).toList(),
    };
    return jsonEncode(payload);
  }

  static String extractPlainText(String rawContent) {
    if (rawContent.isEmpty) {
      return '';
    }

    if (!_looksLikeEncodedDocument(rawContent)) {
      return rawContent;
    }

    return decode(rawContent).plainText;
  }

  static Set<String> extractImageIds(String rawContent) {
    if (rawContent.isEmpty ||
        !_looksLikeEncodedDocument(rawContent) ||
        !rawContent.contains(_imageIdToken)) {
      return const <String>{};
    }

    return decode(rawContent).referencedImageIds;
  }

  static bool _looksLikeEncodedDocument(String rawContent) {
    final int length = rawContent.length;
    int firstNonSpace = 0;
    while (firstNonSpace < length &&
        rawContent.codeUnitAt(firstNonSpace) <= _asciiWhitespaceMax) {
      firstNonSpace++;
    }
    if (firstNonSpace >= length ||
        rawContent.codeUnitAt(firstNonSpace) != _openBraceCodeUnit) {
      return false;
    }
    return rawContent.contains(_docVersionToken);
  }

  static NoteDocument _parseRaw(String rawContent) {
    if (_looksLikeEncodedDocument(rawContent)) {
      final NoteDocument? parsed = _tryDecodeStructured(rawContent);
      if (parsed != null) {
        return parsed;
      }
    }

    return NoteDocument(blocks: <NoteBlock>[NoteBlock(text: rawContent)]);
  }

  static NoteDocument? _tryDecodeStructured(String rawContent) {
    try {
      final Object? decoded = jsonDecode(rawContent);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      final Object? version = decoded[AppStrings.docVersionKey];
      final Object? rawBlocks = decoded[AppStrings.docBlocksKey];
      if (version is! int || rawBlocks is! List<dynamic>) {
        return null;
      }

      final List<NoteBlock> blocks = <NoteBlock>[];
      for (final Object? entry in rawBlocks) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        final NoteBlock? block = _decodeBlock(entry);
        if (block != null) {
          blocks.add(block);
        }
      }

      return NoteDocument(blocks: blocks);
    } catch (_) {
      return null;
    }
  }

  static Map<String, Object?> _encodeBlock(NoteBlock block) {
    final Map<String, Object?> map = <String, Object?>{
      AppStrings.docBlockIdKey: block.id,
      AppStrings.docBlockTypeKey: block.type.name,
    };

    if (block.isTextBlock) {
      if (block.text.isNotEmpty) {
        map[AppStrings.docBlockTextKey] = block.text;
      }
      if (block.spans.isNotEmpty) {
        map[AppStrings.docBlockSpansKey] = block.spans
            .map(_encodeSpan)
            .toList();
      }
      if (block.align != NoteTextAlign.left) {
        map[AppStrings.docBlockAlignKey] = block.align.name;
      }
      if (block.indentLevel > 0) {
        map[AppStrings.docBlockIndentKey] = block.indentLevel;
      }
      if (block.type == NoteBlockType.checkbox && block.isChecked) {
        map[AppStrings.docBlockCheckedKey] = true;
      }
    } else if (block.type == NoteBlockType.image) {
      if (block.imageId != null && block.imageId!.isNotEmpty) {
        map[AppStrings.docBlockImageIdKey] = block.imageId;
      }
      if (block.imageWidth != null) {
        map[AppStrings.docBlockImageWidthKey] = block.imageWidth;
      }
      if (block.imageHeight != null) {
        map[AppStrings.docBlockImageHeightKey] = block.imageHeight;
      }
      if (block.isImageMinimized) {
        map[AppStrings.docBlockImageMinimizedKey] = true;
      }
    }

    return map;
  }

  static Map<String, Object?> _encodeSpan(RichTextSpan span) {
    final Map<String, Object?> map = <String, Object?>{
      AppStrings.docSpanStartKey: span.start,
      AppStrings.docSpanEndKey: span.end,
    };
    if (span.style.bold) {
      map[AppStrings.docSpanBoldKey] = true;
    }
    if (span.style.italic) {
      map[AppStrings.docSpanItalicKey] = true;
    }
    if (span.style.underline) {
      map[AppStrings.docSpanUnderlineKey] = true;
    }
    if (span.style.strikethrough) {
      map[AppStrings.docSpanStrikethroughKey] = true;
    }
    if (span.style.highlight) {
      map[AppStrings.docSpanHighlightKey] = true;
    }
    return map;
  }

  static NoteBlock? _decodeBlock(Map<String, dynamic> map) {
    final String? id = map[AppStrings.docBlockIdKey] is String
        ? map[AppStrings.docBlockIdKey] as String
        : null;
    final NoteBlockType type = _parseBlockType(map[AppStrings.docBlockTypeKey]);

    if (type == NoteBlockType.image) {
      final String? imageId = map[AppStrings.docBlockImageIdKey] is String
          ? map[AppStrings.docBlockImageIdKey] as String
          : null;
      if (imageId == null || imageId.isEmpty) {
        return null;
      }
      final int? width = map[AppStrings.docBlockImageWidthKey] is int
          ? map[AppStrings.docBlockImageWidthKey] as int
          : null;
      final int? height = map[AppStrings.docBlockImageHeightKey] is int
          ? map[AppStrings.docBlockImageHeightKey] as int
          : null;
      final bool isMinimized =
          map[AppStrings.docBlockImageMinimizedKey] == true;
      return NoteBlock(
        id: id,
        type: NoteBlockType.image,
        imageId: imageId,
        imageWidth: width != null && width > 0 ? width : null,
        imageHeight: height != null && height > 0 ? height : null,
        isImageMinimized: isMinimized,
      );
    }

    final String text = map[AppStrings.docBlockTextKey] is String
        ? map[AppStrings.docBlockTextKey] as String
        : '';
    final NoteTextAlign align = _parseAlign(map[AppStrings.docBlockAlignKey]);
    final int rawIndent = map[AppStrings.docBlockIndentKey] is int
        ? map[AppStrings.docBlockIndentKey] as int
        : 0;
    final int indent = rawIndent.clamp(0, AppDimensions.editorMaxIndentLevel);
    final bool isChecked =
        type == NoteBlockType.checkbox &&
        map[AppStrings.docBlockCheckedKey] == true;

    final List<RichTextSpan> spans = type.isTextBlock
        ? _decodeSpans(map[AppStrings.docBlockSpansKey], text.length)
        : const <RichTextSpan>[];

    return NoteBlock(
      id: id,
      type: type,
      text: type.isTextBlock ? text : '',
      spans: spans,
      align: type.isTextBlock ? align : NoteTextAlign.left,
      indentLevel: type.isTextBlock ? indent : 0,
      isChecked: isChecked,
    );
  }

  static List<RichTextSpan> _decodeSpans(Object? rawSpans, int textLength) {
    if (rawSpans is! List<dynamic> || textLength <= 0) {
      return const <RichTextSpan>[];
    }

    final List<RichTextSpan> spans = <RichTextSpan>[];
    for (final Object? entry in rawSpans) {
      if (entry is! Map<String, dynamic>) {
        continue;
      }
      final Object? rawStart = entry[AppStrings.docSpanStartKey];
      final Object? rawEnd = entry[AppStrings.docSpanEndKey];
      if (rawStart is! int || rawEnd is! int) {
        continue;
      }
      final RichInlineStyle style = RichInlineStyle(
        bold: entry[AppStrings.docSpanBoldKey] == true,
        italic: entry[AppStrings.docSpanItalicKey] == true,
        underline: entry[AppStrings.docSpanUnderlineKey] == true,
        strikethrough: entry[AppStrings.docSpanStrikethroughKey] == true,
        highlight: entry[AppStrings.docSpanHighlightKey] == true,
      );
      if (!style.isEmpty) {
        spans.add(RichTextSpan(start: rawStart, end: rawEnd, style: style));
      }
    }

    return RichTextSpanUtils.normalize(spans, textLength);
  }

  static NoteBlockType _parseBlockType(Object? value) {
    return value is String
        ? (_blockTypeByName[value] ?? NoteBlockType.paragraph)
        : NoteBlockType.paragraph;
  }

  static NoteTextAlign _parseAlign(Object? value) {
    return value is String
        ? (_alignByName[value] ?? NoteTextAlign.left)
        : NoteTextAlign.left;
  }
}
