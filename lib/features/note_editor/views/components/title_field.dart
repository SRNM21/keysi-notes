import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/extensions/note_editor.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/data/editor_theme.dart';

class TitleField extends StatefulWidget {
  const TitleField({super.key});

  @override
  State<TitleField> createState() => _TitleFieldState();
}

class _TitleFieldState extends State<TitleField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final NoteEditorState state = context.noteEditorBloc.state;
    _controller = TextEditingController(text: state.title);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
          controller: _controller,
          decoration: InputDecoration(
            hintText: Config.noteEditorTitleHint,
            focusColor: colors.secondary,
          ),
          style: context.textTheme.headlineSmall?.copyWith(
            color: colors.primary,
          ),
          cursorColor: colors.secondary,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          onChanged: _onChanged,
          minLines: 1,
          maxLines: null,
        ),
      ),
    );
  }

  void _onChanged(String text) {
    context.noteEditorBloc.add(TitleChangedEvent(text));
  }
}
