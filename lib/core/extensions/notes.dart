import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';

extension NoteContext on BuildContext {
  NotesBloc get notesBloc => read<NotesBloc>();
}
