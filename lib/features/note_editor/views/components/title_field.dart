import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/data/editor_theme.dart';

class TitleField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  const TitleField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Theme(
      data: NoteEditorTheme.apply(
        context,
        hintStyle: context.textTheme.headlineSmall?.copyWith(
          color: colors.tertiary,
        ),
        focusColor: colors.secondary,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppStyle.s2),
        child: TextField(
          key: const Key(AppStrings.editorTitleFieldKey),
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            hintText: AppStrings.noteEditorTitleHint,
            focusColor: colors.secondary,
          ),
          style: context.textTheme.headlineSmall?.copyWith(
            color: colors.primary,
          ),
          cursorColor: colors.secondary,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => onSubmitted(),
          onChanged: onChanged,
          minLines: 1,
          maxLines: null,
        ),
      ),
    );
  }
}
