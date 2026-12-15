import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/data/editor_theme.dart';
import 'package:keysi_notes/features/note_editor/views/components/content_field.dart';
import 'package:keysi_notes/features/note_editor/views/components/editor_header.dart';
import 'package:keysi_notes/features/note_editor/views/components/list_field.dart';
import 'package:keysi_notes/features/note_editor/views/components/status.dart';
import 'package:keysi_notes/features/note_editor/views/components/title_field.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';

class NoteEditorLayout extends StatelessWidget {
  final NoteEditorState state;
  final VoidCallback onBack;
  final VoidCallback onMove;
  final PopInvokedWithResultCallback<Object?> onPopInvokedWithResult;

  const NoteEditorLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onMove,
    required this.onPopInvokedWithResult,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: onPopInvokedWithResult,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              EditorHeader(onBack: onBack, onMove: onMove),
              Expanded(child: _NoteEditorBody(state: state)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteEditorBody extends StatelessWidget {
  final NoteEditorState state;

  const _NoteEditorBody({required this.state});

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      NoteEditorStatus.initial => const SizedBox.shrink(),
      NoteEditorStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      NoteEditorStatus.loaded ||
      NoteEditorStatus.saved => _NoteEditorSheet(type: state.type),
      NoteEditorStatus.error => Center(
        child: Text(AppStrings.errorPrefix(state.errorMessage ?? '')),
      ),
    };
  }
}

class _NoteEditorSheet extends StatelessWidget {
  final NoteType type;

  const _NoteEditorSheet({required this.type});

  @override
  Widget build(BuildContext context) {
    return KeysiSheetSurface(
      margin: const EdgeInsets.only(top: AppStyle.s2),
      padding: const EdgeInsets.all(AppStyle.s5),
      child: SingleChildScrollView(
        child: Column(
          spacing: AppStyle.s4,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const TitleField(),
            BlocBuilder<NoteEditorBloc, NoteEditorState>(
              buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
                  prev.type != curr.type ||
                  prev.updatedAt != curr.updatedAt ||
                  prev.content != curr.content ||
                  prev.checklistItems.length != curr.checklistItems.length,
              builder: (BuildContext context, NoteEditorState editorState) =>
                  Status(state: editorState),
            ),
            switch (type) {
              NoteType.list => Theme(
                data: NoteEditorTheme.apply(context),
                child: BlocBuilder<NoteEditorBloc, NoteEditorState>(
                  buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
                      prev.checklistItems != curr.checklistItems,
                  builder:
                      (BuildContext context, NoteEditorState editorState) =>
                          ListField(state: editorState),
                ),
              ),
              NoteType.text => const ContentField(),
            },
          ],
        ),
      ),
    );
  }
}
