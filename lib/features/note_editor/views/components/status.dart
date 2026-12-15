import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/views/components/status_chip.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class Status extends StatelessWidget {
  final NoteEditorState state;

  const Status({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final bool isTextNote = state.type == NoteType.text;

    return Wrap(
      spacing: AppStyle.s2,
      runSpacing: AppStyle.s2,
      children: <Widget>[
        StatusChip(
          icon: LucideIcons.calendar600,
          label: GDateFormat.editorTimestamp(state.updatedAt),
        ),
        StatusChip(
          icon: isTextNote
              ? LucideIcons.caseSensitive600
              : LucideIcons.listTodo600,
          label: isTextNote
              ? state.content.characters.length.pluralize(
                  AppStrings.characterSingular,
                )
              : state.checklistItems.length.pluralize(AppStrings.itemSingular),
        ),
      ],
    );
  }
}
