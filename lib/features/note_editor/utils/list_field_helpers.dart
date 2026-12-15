import 'package:flutter/material.dart';
import 'package:keysi_notes/features/note_editor/types/paste_split_result.dart';

export 'package:keysi_notes/features/note_editor/types/paste_split_result.dart';

class ListFieldHelpers {
  const ListFieldHelpers._();

  static bool isCursorAtStart(TextEditingController controller) =>
      controller.selection.isCollapsed && controller.selection.baseOffset == 0;

  static String textBeforeCursor(TextEditingController controller) {
    final int start = controller.selection.isValid
        ? controller.selection.start
        : controller.text.length;
    return controller.text.substring(0, start);
  }

  static String textAfterCursor(TextEditingController controller) {
    final int end = controller.selection.isValid
        ? controller.selection.end
        : controller.text.length;
    return controller.text.substring(end);
  }

  static PasteSplitResult parsePaste(String text, int cursorPosition) {
    final int clampedCursor = cursorPosition.clamp(0, text.length);

    int focusLine = 0;
    int focusOffset = 0;
    for (int i = 0; i < clampedCursor; i++) {
      if (text[i] == '\n') {
        focusLine++;
        focusOffset = 0;
      } else if (text[i] == '\r') {
        if (i + 1 < text.length && text[i + 1] == '\n') {
          continue;
        }
        focusLine++;
        focusOffset = 0;
      } else {
        focusOffset++;
      }
    }

    final String normalized = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');

    return PasteSplitResult(
      lines: normalized.split('\n'),
      focusLine: focusLine,
      focusOffset: focusOffset,
    );
  }
}
