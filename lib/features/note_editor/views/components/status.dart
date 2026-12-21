import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/views/components/status_chip.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class Status extends StatelessWidget {
  final NoteEditorState state;

  const Status({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final int imageCount = state.document.imageCount;

    return Wrap(
      spacing: AppStyle.s2,
      runSpacing: AppStyle.s2,
      children: <Widget>[
        StatusChip(
          icon: LucideIcons.calendar600,
          label: GDateFormat.editorTimestamp(state.updatedAt),
        ),
        StatusChip(
          icon: LucideIcons.caseSensitive600,
          label: state.document.characterCount.pluralize(
            AppStrings.characterSingular,
          ),
        ),
        if (imageCount > 0)
          StatusChip(
            icon: LucideIcons.image600,
            label: imageCount.pluralize(AppStrings.imageSingular),
          ),
      ],
    );
  }
}
