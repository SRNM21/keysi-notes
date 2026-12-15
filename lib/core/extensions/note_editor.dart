import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';

extension NoteEditorContext on BuildContext {
  NoteEditorBloc get noteEditorBloc => read<NoteEditorBloc>();
}
