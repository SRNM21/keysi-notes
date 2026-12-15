import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/extensions/note_editor.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/data/editor_theme.dart';

class ContentField extends StatefulWidget {
  const ContentField({super.key});

  @override
  State<ContentField> createState() => _ContentFieldState();
}

class _ContentFieldState extends State<ContentField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final NoteEditorState state = context.noteEditorBloc.state;
    _controller = TextEditingController(text: state.content);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color secondary = context.colors.secondary;

    return Theme(
      data: NoteEditorTheme.apply(context),
      child: TextField(
        controller: _controller,
        minLines: 1,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        decoration: InputDecoration(
          hintText: Config.noteEditorContentHint,
          focusColor: secondary,
        ),
        style: context.textTheme.bodyMedium,
        cursorColor: secondary,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        onChanged: _onChanged,
      ),
    );
  }

  void _onChanged(String text) {
    context.noteEditorBloc.add(ContentChangedEvent(text));
  }
}
