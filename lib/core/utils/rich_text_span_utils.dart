import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

class RichTextSpanUtils {
  const RichTextSpanUtils._();

  static List<RichTextSpan> normalize(
    List<RichTextSpan> spans,
    int textLength,
  ) {
    if (textLength <= 0 || spans.isEmpty) {
      return const <RichTextSpan>[];
    }

    if (_isAlreadyNormalized(spans, textLength)) {
      return spans;
    }

    final List<RichTextSpan> clamped = <RichTextSpan>[];
    final Set<int> points = <int>{};

    for (final RichTextSpan span in spans) {
      if (span.style.isEmpty) {
        continue;
      }
      final int start = span.start.clamp(0, textLength);
      final int end = span.end.clamp(0, textLength);
      if (end <= start) {
        continue;
      }
      clamped.add(RichTextSpan(start: start, end: end, style: span.style));
      points
        ..add(start)
        ..add(end);
    }

    if (clamped.isEmpty) {
      return const <RichTextSpan>[];
    }

    final List<int> sortedPoints = points.toList()..sort();
    final List<RichTextSpan> result = <RichTextSpan>[];

    for (int i = 0; i < sortedPoints.length - 1; i++) {
      final int segStart = sortedPoints[i];
      final int segEnd = sortedPoints[i + 1];
      if (segEnd <= segStart) {
        continue;
      }

      RichInlineStyle merged = RichInlineStyle.empty;
      for (final RichTextSpan span in clamped) {
        if (span.start <= segStart && span.end >= segEnd) {
          merged = merged.merge(span.style);
        }
      }

      if (merged.isEmpty) {
        continue;
      }

      if (result.isNotEmpty &&
          result.last.end == segStart &&
          result.last.style == merged) {
        result[result.length - 1] = result.last.copyWith(end: segEnd);
      } else {
        result.add(RichTextSpan(start: segStart, end: segEnd, style: merged));
      }
    }

    return List<RichTextSpan>.unmodifiable(result);
  }

  static bool _isAlreadyNormalized(List<RichTextSpan> spans, int textLength) {
    int prevEnd = -1;
    RichInlineStyle? prevStyle;

    for (final RichTextSpan span in spans) {
      if (span.style.isEmpty ||
          span.start < 0 ||
          span.end <= span.start ||
          span.end > textLength) {
        return false;
      }
      if (span.start < prevEnd) {
        return false;
      }
      if (span.start == prevEnd && span.style == prevStyle) {
        return false;
      }
      prevEnd = span.end;
      prevStyle = span.style;
    }

    return true;
  }

  static RichInlineStyle styleAtOffset(List<RichTextSpan> spans, int offset) {
    if (spans.isEmpty || offset < 0) {
      return RichInlineStyle.empty;
    }

    final int lookupOffset = offset > 0 ? offset - 1 : 0;
    for (final RichTextSpan span in spans) {
      if (span.start <= lookupOffset && span.end > lookupOffset) {
        return span.style;
      }
    }

    return RichInlineStyle.empty;
  }

  static RichInlineStyle commonStyleInRange(
    List<RichTextSpan> spans,
    int start,
    int end,
  ) {
    if (end <= start) {
      return styleAtOffset(spans, start);
    }

    if (spans.isEmpty) {
      return RichInlineStyle.empty;
    }

    final List<RichTextSpan> normalized = normalize(spans, end);
    int cursor = start;
    RichInlineStyle? common;

    for (final RichTextSpan span in normalized) {
      if (span.end <= cursor) {
        continue;
      }
      if (span.start > cursor) {
        return RichInlineStyle.empty;
      }

      common = common == null ? span.style : common.intersect(span.style);
      if (common.isEmpty) {
        return RichInlineStyle.empty;
      }

      cursor = math.min(span.end, end);
      if (cursor >= end) {
        break;
      }
    }

    if (cursor < end) {
      return RichInlineStyle.empty;
    }

    return common ?? RichInlineStyle.empty;
  }

  static List<RichTextSpan> toggleAttributeInRange({
    required List<RichTextSpan> spans,
    required int textLength,
    required int start,
    required int end,
    required RichInlineAttribute attribute,
  }) {
    final int clampedStart = start.clamp(0, textLength);
    final int clampedEnd = end.clamp(0, textLength);
    if (clampedEnd <= clampedStart) {
      return normalize(spans, textLength);
    }

    final List<RichTextSpan> normalized = normalize(spans, textLength);
    final bool isAllEnabled = commonStyleInRange(
      normalized,
      clampedStart,
      clampedEnd,
    ).has(attribute);
    final bool nextEnabled = !isAllEnabled;

    final Set<int> points = <int>{0, textLength, clampedStart, clampedEnd};
    for (final RichTextSpan span in normalized) {
      points
        ..add(span.start)
        ..add(span.end);
    }

    final List<int> sortedPoints = points.toList()..sort();
    final List<RichTextSpan> updated = <RichTextSpan>[];
    int spanIndex = 0;

    for (int i = 0; i < sortedPoints.length - 1; i++) {
      final int segStart = sortedPoints[i];
      final int segEnd = sortedPoints[i + 1];
      if (segEnd <= segStart) {
        continue;
      }

      while (spanIndex < normalized.length &&
          normalized[spanIndex].end <= segStart) {
        spanIndex++;
      }

      final RichInlineStyle baseStyle =
          spanIndex < normalized.length &&
              normalized[spanIndex].start <= segStart &&
              normalized[spanIndex].end >= segEnd
          ? normalized[spanIndex].style
          : RichInlineStyle.empty;

      final bool insideSelection =
          segStart >= clampedStart && segEnd <= clampedEnd;
      final RichInlineStyle nextStyle = insideSelection
          ? baseStyle.withAttribute(attribute, nextEnabled)
          : baseStyle;

      if (!nextStyle.isEmpty) {
        updated.add(
          RichTextSpan(start: segStart, end: segEnd, style: nextStyle),
        );
      }
    }

    return normalize(updated, textLength);
  }

  static List<RichTextSpan> reconcileEdit({
    required String oldText,
    required String newText,
    required List<RichTextSpan> oldSpans,
    required RichInlineStyle typingStyle,
    TextSelection? newSelection,
  }) {
    if (oldText == newText) {
      return normalize(oldSpans, newText.length);
    }

    final _TextDiff diff = _computeDiff(
      oldText: oldText,
      newText: newText,
      newSelection: newSelection,
    );

    final int delta = diff.newEnd - diff.oldEnd;
    final List<RichTextSpan> next = <RichTextSpan>[];

    for (final RichTextSpan span in oldSpans) {
      if (span.start < diff.start) {
        final int beforeEnd = math.min(span.end, diff.start);
        if (beforeEnd > span.start) {
          next.add(span.copyWith(end: beforeEnd));
        }
      }

      if (span.end > diff.oldEnd) {
        final int afterStart = math.max(span.start, diff.oldEnd) + delta;
        final int afterEnd = span.end + delta;
        if (afterEnd > afterStart) {
          next.add(span.copyWith(start: afterStart, end: afterEnd));
        }
      }
    }

    if (diff.newEnd > diff.start && !typingStyle.isEmpty) {
      next.add(
        RichTextSpan(start: diff.start, end: diff.newEnd, style: typingStyle),
      );
    }

    return normalize(next, newText.length);
  }

  static List<RichTextSpan> slice(
    List<RichTextSpan> spans,
    int start,
    int end,
  ) {
    if (end <= start || spans.isEmpty) {
      return const <RichTextSpan>[];
    }

    final List<RichTextSpan> sliced = <RichTextSpan>[];
    for (final RichTextSpan span in spans) {
      if (span.end <= start || span.start >= end) {
        continue;
      }
      final int s = math.max(span.start, start) - start;
      final int e = math.min(span.end, end) - start;
      if (e > s) {
        sliced.add(RichTextSpan(start: s, end: e, style: span.style));
      }
    }

    return normalize(sliced, end - start);
  }

  static List<RichTextSpan> concat({
    required List<RichTextSpan> first,
    required int firstLength,
    required List<RichTextSpan> second,
    required int secondLength,
  }) {
    final List<RichTextSpan> combined = <RichTextSpan>[
      ...first,
      for (final RichTextSpan span in second)
        span.copyWith(
          start: span.start + firstLength,
          end: span.end + firstLength,
        ),
    ];
    return normalize(combined, firstLength + secondLength);
  }

  static int clampOffsetToValidUtf16(String text, int offset) {
    final int clamped = offset.clamp(0, text.length);
    if (clamped > 0 && clamped < text.length) {
      final int codeUnit = text.codeUnitAt(clamped);
      if (codeUnit >= AppDimensions.utf16LowSurrogateMin &&
          codeUnit <= AppDimensions.utf16LowSurrogateMax) {
        return clamped - 1;
      }
    }
    return clamped;
  }

  static TextSpan buildTextSpan({
    required String text,
    required List<RichTextSpan> spans,
    required TextStyle? baseStyle,
    required Color highlightColor,
    TextRange? composingRange,
    bool forceLineThrough = false,
    bool includeDecorationColor = false,
  }) {
    if (text.isEmpty) {
      return TextSpan(style: baseStyle, text: '');
    }

    final bool hasComposing =
        composingRange != null &&
        composingRange.isValid &&
        !composingRange.isCollapsed;

    if (spans.isEmpty && !hasComposing) {
      return TextSpan(style: baseStyle, text: text);
    }

    final List<RichTextSpan> normalized = normalize(spans, text.length);
    final int compStart = hasComposing
        ? clampOffsetToValidUtf16(text, composingRange.start)
        : -1;
    final int compEnd = hasComposing
        ? clampOffsetToValidUtf16(text, composingRange.end)
        : -1;
    final bool validComposing = hasComposing && compEnd > compStart;

    final List<InlineSpan> children = <InlineSpan>[];
    int cursor = 0;

    void emitRange(int rangeStart, int rangeEnd, RichInlineStyle inlineStyle) {
      if (rangeEnd <= rangeStart) {
        return;
      }

      if (!validComposing || rangeEnd <= compStart || rangeStart >= compEnd) {
        children.add(
          TextSpan(
            text: text.substring(rangeStart, rangeEnd),
            style: _resolveSegmentStyle(
              baseStyle: baseStyle,
              inlineStyle: inlineStyle,
              isComposing: false,
              highlightColor: highlightColor,
              forceLineThrough: forceLineThrough,
              includeDecorationColor: includeDecorationColor,
            ),
          ),
        );
        return;
      }

      if (rangeStart < compStart) {
        children.add(
          TextSpan(
            text: text.substring(rangeStart, compStart),
            style: _resolveSegmentStyle(
              baseStyle: baseStyle,
              inlineStyle: inlineStyle,
              isComposing: false,
              highlightColor: highlightColor,
              forceLineThrough: forceLineThrough,
              includeDecorationColor: includeDecorationColor,
            ),
          ),
        );
      }

      final int overlapStart = math.max(rangeStart, compStart);
      final int overlapEnd = math.min(rangeEnd, compEnd);
      if (overlapEnd > overlapStart) {
        children.add(
          TextSpan(
            text: text.substring(overlapStart, overlapEnd),
            style: _resolveSegmentStyle(
              baseStyle: baseStyle,
              inlineStyle: inlineStyle,
              isComposing: true,
              highlightColor: highlightColor,
              forceLineThrough: forceLineThrough,
              includeDecorationColor: includeDecorationColor,
            ),
          ),
        );
      }

      if (rangeEnd > compEnd) {
        children.add(
          TextSpan(
            text: text.substring(compEnd, rangeEnd),
            style: _resolveSegmentStyle(
              baseStyle: baseStyle,
              inlineStyle: inlineStyle,
              isComposing: false,
              highlightColor: highlightColor,
              forceLineThrough: forceLineThrough,
              includeDecorationColor: includeDecorationColor,
            ),
          ),
        );
      }
    }

    for (final RichTextSpan span in normalized) {
      final int spanStart = clampOffsetToValidUtf16(text, span.start);
      final int spanEnd = clampOffsetToValidUtf16(text, span.end);
      if (spanEnd <= cursor || spanEnd <= spanStart) {
        continue;
      }
      final int effectiveStart = math.max(spanStart, cursor);
      if (effectiveStart > cursor) {
        emitRange(cursor, effectiveStart, RichInlineStyle.empty);
      }
      emitRange(effectiveStart, spanEnd, span.style);
      cursor = spanEnd;
    }

    if (cursor < text.length) {
      emitRange(cursor, text.length, RichInlineStyle.empty);
    }

    return TextSpan(style: baseStyle, children: children);
  }

  static TextStyle? _resolveSegmentStyle({
    required TextStyle? baseStyle,
    required RichInlineStyle inlineStyle,
    required bool isComposing,
    required Color highlightColor,
    required bool forceLineThrough,
    required bool includeDecorationColor,
  }) {
    if (inlineStyle.isEmpty && !isComposing) {
      return null;
    }

    final bool underline = inlineStyle.underline || isComposing;
    final bool lineThrough = inlineStyle.strikethrough || forceLineThrough;
    final TextDecoration? decoration;
    if (underline && lineThrough) {
      decoration = TextDecoration.combine(const <TextDecoration>[
        TextDecoration.underline,
        TextDecoration.lineThrough,
      ]);
    } else if (underline) {
      decoration = TextDecoration.underline;
    } else if (lineThrough) {
      decoration = TextDecoration.lineThrough;
    } else {
      decoration = null;
    }

    return TextStyle(
      fontWeight: inlineStyle.bold ? FontWeight.w700 : null,
      fontStyle: inlineStyle.italic ? FontStyle.italic : null,
      decoration: decoration,
      decorationColor: includeDecorationColor ? baseStyle?.color : null,
      backgroundColor: inlineStyle.highlight ? highlightColor : null,
    );
  }

  static _TextDiff _computeDiff({
    required String oldText,
    required String newText,
    TextSelection? newSelection,
  }) {
    if (newSelection != null &&
        newSelection.isValid &&
        newSelection.isCollapsed) {
      final int newEnd = newSelection.baseOffset.clamp(0, newText.length);
      final int suffixLen = newText.length - newEnd;
      if (suffixLen <= oldText.length) {
        final int oldEnd = oldText.length - suffixLen;
        if (_suffixEquals(oldText, oldEnd, newText, newEnd, suffixLen)) {
          int prefixLen = 0;
          final int maxPrefix = math.min(oldEnd, newEnd);
          while (prefixLen < maxPrefix &&
              oldText.codeUnitAt(prefixLen) == newText.codeUnitAt(prefixLen)) {
            prefixLen++;
          }
          return _TextDiff(start: prefixLen, oldEnd: oldEnd, newEnd: newEnd);
        }
      }
    }

    int prefixLen = 0;
    final int minLen = math.min(oldText.length, newText.length);
    while (prefixLen < minLen &&
        oldText.codeUnitAt(prefixLen) == newText.codeUnitAt(prefixLen)) {
      prefixLen++;
    }

    int suffixLen = 0;
    final int maxSuffix = minLen - prefixLen;
    while (suffixLen < maxSuffix &&
        oldText.codeUnitAt(oldText.length - 1 - suffixLen) ==
            newText.codeUnitAt(newText.length - 1 - suffixLen)) {
      suffixLen++;
    }

    return _TextDiff(
      start: prefixLen,
      oldEnd: oldText.length - suffixLen,
      newEnd: newText.length - suffixLen,
    );
  }

  static bool _suffixEquals(
    String oldText,
    int oldOffset,
    String newText,
    int newOffset,
    int length,
  ) {
    for (int i = 0; i < length; i++) {
      if (oldText.codeUnitAt(oldOffset + i) !=
          newText.codeUnitAt(newOffset + i)) {
        return false;
      }
    }
    return true;
  }
}

class _TextDiff {
  final int start;
  final int oldEnd;
  final int newEnd;

  const _TextDiff({
    required this.start,
    required this.oldEnd,
    required this.newEnd,
  });
}
