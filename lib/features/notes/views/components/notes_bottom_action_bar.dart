import 'dart:async';

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/notes.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/move_folder_sheet.dart';
import 'package:keysi_notes/features/shared/views/components/note_delete_confirmation_dialog.dart';
import 'package:keysi_notes/features/shared/views/components/selection_bottom_action_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NotesBottomActionBar extends StatelessWidget {
  final NotesLoaded state;

  const NotesBottomActionBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final List<String> selectedIds = state.selectedIds.toList();
    final bool allPinned = state.allSelectedPinned;

    return SelectionBottomActionBar(
      visible: state.isSelectionMode,
      actions: <SelectionAction>[
        SelectionAction(
          icon: LucideIcons.trash2600,
          label: AppStrings.deleteAction,
          variant: KButtonVariant.destructiveGhost,
          onPressed: () =>
              unawaited(_showConfirmDeleteDialog(context, selectedIds)),
        ),
        SelectionAction(
          icon: LucideIcons.lockKeyhole600,
          label: AppStrings.hideAction,
          onPressed: () => context.notesBloc.add(HideNotesEvent(selectedIds)),
        ),
        SelectionAction(
          icon: LucideIcons.folderInput600,
          label: AppStrings.moveAction,
          onPressed: () => _showMoveFolderSheet(context, selectedIds),
        ),
        SelectionAction(
          icon: allPinned ? LucideIcons.pinOff600 : LucideIcons.pin600,
          label: allPinned ? AppStrings.unpinAction : AppStrings.pinAction,
          onPressed: () => context.notesBloc.add(
            TogglePinNotesEvent(selectedIds, !allPinned),
          ),
        ),
      ],
    );
  }

  void _showMoveFolderSheet(BuildContext context, List<String> selectedIds) {
    MoveFolderSheet.show(
      context: context,
      onFolderSelected: (String? folderId) {
        context.notesBloc.add(MoveNotesEvent(selectedIds, folderId));
      },
    );
  }

  Future<void> _showConfirmDeleteDialog(
    BuildContext context,
    List<String> selectedIds,
  ) async {
    final NotesBloc bloc = context.notesBloc;
    final bool? confirmed = await DeleteConfirmationDialog.show(
      context: context,
      count: selectedIds.length,
    );

    if (confirmed == true && !bloc.isClosed) {
      bloc.add(DeleteNotesEvent(selectedIds));
      bloc.add(const ClearSelection());
    }
  }
}
