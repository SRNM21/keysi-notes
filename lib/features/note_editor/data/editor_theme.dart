import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';

class NoteEditorTheme {
  const NoteEditorTheme._();

  static ThemeData apply(
    BuildContext context, {
    TextStyle? hintStyle,
    Color? focusColor,
  }) {
    const InputBorder noBorder = InputBorder.none;
    final ColorScheme colors = context.colors;

    return context.theme.copyWith(
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.secondary,
        selectionColor: colors.tertiary.withValues(
          alpha: AppDimensions.alphaSelectionHighlight,
        ),
        selectionHandleColor: colors.secondary,
      ),
      inputDecorationTheme: context.theme.inputDecorationTheme.copyWith(
        border: noBorder,
        enabledBorder: noBorder,
        focusedBorder: noBorder,
        disabledBorder: noBorder,
        errorBorder: noBorder,
        focusedErrorBorder: noBorder,
        filled: false,
        hintStyle:
            hintStyle ??
            context.textTheme.bodyMedium?.copyWith(color: colors.tertiary),
        focusColor: focusColor,
        isDense: true,
        contentPadding: AppDimensions.noteEditorHorizontalPadding,
      ),
    );
  }

  static TextStyle? blockTextStyle(
    BuildContext context,
    NoteBlockType type, {
    bool isChecked = false,
  }) {
    final TextTheme textTheme = context.textTheme;
    final ColorScheme colors = context.colors;

    final TextStyle? baseStyle = switch (type) {
      NoteBlockType.heading1 => textTheme.headlineLarge?.copyWith(
        color: colors.onSurface,
      ),
      NoteBlockType.heading2 => textTheme.headlineMedium?.copyWith(
        color: colors.onSurface,
      ),
      NoteBlockType.heading3 => textTheme.headlineSmall?.copyWith(
        color: colors.onSurface,
      ),
      NoteBlockType.quote => textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
        fontStyle: FontStyle.italic,
      ),
      NoteBlockType.paragraph ||
      NoteBlockType.bulletList ||
      NoteBlockType.orderedList ||
      NoteBlockType.checkbox ||
      NoteBlockType.divider ||
      NoteBlockType.image => textTheme.bodyMedium?.copyWith(
        color: colors.onSurface,
      ),
    };

    if (type == NoteBlockType.checkbox && isChecked) {
      final Color disabledColor = context.theme.disabledColor;
      return baseStyle?.copyWith(
        color: disabledColor,
        decoration: TextDecoration.lineThrough,
        decorationColor: disabledColor,
      );
    }

    return baseStyle;
  }
}
