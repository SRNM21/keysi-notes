import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/extensions/theme.dart';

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
        hintStyle:
            hintStyle ??
            context.textTheme.bodyMedium?.copyWith(color: colors.tertiary),
        focusColor: focusColor,
        fillColor: colors.surfaceContainerLow,
        isDense: true,
        contentPadding: Config.noteEditorHorizontalPadding,
      ),
    );
  }
}
