import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/utils/rich_text_span_utils.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

class RichTextEditingController extends TextEditingController {
  List<RichTextSpan> _spans;
  RichInlineStyle typingStyle;
  bool _isChecked;
  bool _isProgrammaticUpdate = false;

  RichTextEditingController({
    super.text,
    List<RichTextSpan> spans = const <RichTextSpan>[],
    bool isChecked = false,
  }) : _spans = RichTextSpanUtils.normalize(spans, (text ?? '').length),
       typingStyle = RichInlineStyle.empty,
       _isChecked = isChecked;

  List<RichTextSpan> get spans => _spans;

  bool get isChecked => _isChecked;

  bool get isProgrammaticUpdate => _isProgrammaticUpdate;

  void syncChecked(bool checked) {
    _isChecked = checked;
  }

  void applyProgrammaticState({
    required String text,
    required List<RichTextSpan> spans,
    required bool isChecked,
    TextSelection? selection,
  }) {
    _isProgrammaticUpdate = true;
    try {
      _spans = RichTextSpanUtils.normalize(spans, text.length);
      _isChecked = isChecked;

      final TextSelection nextSelection;
      if (selection != null) {
        if (!selection.isValid) {
          nextSelection = const TextSelection.collapsed(offset: -1);
        } else {
          final int base = selection.baseOffset.clamp(0, text.length);
          final int extent = selection.extentOffset.clamp(0, text.length);
          nextSelection = TextSelection(baseOffset: base, extentOffset: extent);
        }
      } else if (value.text == text && value.selection.isValid) {
        final int base = value.selection.baseOffset.clamp(0, text.length);
        final int extent = value.selection.extentOffset.clamp(0, text.length);
        nextSelection = TextSelection(baseOffset: base, extentOffset: extent);
      } else {
        nextSelection = const TextSelection.collapsed(offset: -1);
      }

      typingStyle = nextSelection.isValid
          ? RichTextSpanUtils.commonStyleInRange(
              _spans,
              nextSelection.start,
              nextSelection.end,
            )
          : RichInlineStyle.empty;

      super.value = TextEditingValue(text: text, selection: nextSelection);
    } finally {
      _isProgrammaticUpdate = false;
    }
  }

  void clearSelection() {
    if (!value.selection.isValid && !value.isComposingRangeValid) {
      typingStyle = RichInlineStyle.empty;
      return;
    }
    _isProgrammaticUpdate = true;
    try {
      typingStyle = RichInlineStyle.empty;
      super.value = TextEditingValue(text: value.text);
    } finally {
      _isProgrammaticUpdate = false;
    }
  }

  @override
  set value(TextEditingValue newValue) {
    if (_isProgrammaticUpdate) {
      super.value = newValue;
      return;
    }

    final TextEditingValue previous = value;
    if (newValue.text != previous.text) {
      _spans = RichTextSpanUtils.reconcileEdit(
        oldText: previous.text,
        newText: newValue.text,
        oldSpans: _spans,
        typingStyle: typingStyle,
        newSelection: newValue.selection,
      );

      if (newValue.text.length < previous.text.length &&
          newValue.selection.isValid &&
          newValue.selection.isCollapsed) {
        typingStyle = RichTextSpanUtils.styleAtOffset(
          _spans,
          newValue.selection.baseOffset,
        );
      }
      super.value = newValue;
      return;
    }

    if (newValue.selection != previous.selection) {
      typingStyle = newValue.selection.isValid
          ? RichTextSpanUtils.commonStyleInRange(
              _spans,
              newValue.selection.start,
              newValue.selection.end,
            )
          : RichInlineStyle.empty;
    }

    super.value = newValue;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final Color highlightColor = context.theme.brightness == Brightness.dark
        ? AppColors.editorHighlightDark
        : AppColors.editorHighlightLight;

    return RichTextSpanUtils.buildTextSpan(
      text: value.text,
      spans: _spans,
      baseStyle: style,
      highlightColor: highlightColor,
      composingRange: withComposing ? value.composing : null,
      forceLineThrough: _isChecked,
      includeDecorationColor: true,
    );
  }
}
