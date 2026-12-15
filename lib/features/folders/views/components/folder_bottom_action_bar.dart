import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/views/components/folder_delete_confirmation_dialog.dart';
import 'package:keysi_notes/features/folders/views/components/folder_name_dialog.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/selection_bottom_action_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FolderBottomActionBar extends StatelessWidget {
  final FoldersLoaded state;

  const FolderBottomActionBar({super.key, required this.state});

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
        if (state.showPinAction)
          SelectionAction(
            icon: allPinned ? LucideIcons.pinOff600 : LucideIcons.pin600,
            label: allPinned ? AppStrings.unpinAction : AppStrings.pinAction,
            onPressed: () {
              final FoldersBloc bloc = context.read<FoldersBloc>();
              bloc.add(TogglePinFoldersEvent(selectedIds, !allPinned));
              bloc.add(const ClearSelection());
            },
          ),
        if (state.canEditSelection)
          SelectionAction(
            icon: LucideIcons.squarePen600,
            label: AppStrings.editAction,
            onPressed: () => unawaited(
              _showEditFolderDialog(context, state.selectedFolders.first),
            ),
          ),
      ],
    );
  }

  Future<void> _showConfirmDeleteDialog(
    BuildContext context,
    List<String> selectedIds,
  ) {
    return FolderDeleteConfirmationDialog.show(
      context,
      foldersBloc: context.read<FoldersBloc>(),
      selectedIds: selectedIds,
    );
  }

  Future<void> _showEditFolderDialog(BuildContext context, Folder folder) {
    return FolderNameDialog.show(
      context,
      foldersBloc: context.read<FoldersBloc>(),
      folder: folder,
    );
  }
}
