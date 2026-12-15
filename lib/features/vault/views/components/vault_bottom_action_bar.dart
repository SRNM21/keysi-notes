import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/note_delete_confirmation_dialog.dart';
import 'package:keysi_notes/features/shared/views/components/selection_bottom_action_bar.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VaultBottomActionBar extends StatelessWidget {
  final VaultUnlocked state;

  const VaultBottomActionBar({super.key, required this.state});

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
          onPressed: () => unawaited(_confirmDelete(context, selectedIds)),
        ),
        SelectionAction(
          icon: LucideIcons.lockKeyholeOpen600,
          label: AppStrings.moveToPublicAction,
          onPressed: () =>
              context.read<VaultBloc>().add(UnhideVaultNotes(selectedIds)),
        ),
        SelectionAction(
          icon: allPinned ? LucideIcons.pinOff600 : LucideIcons.pin600,
          label: allPinned ? AppStrings.unpinAction : AppStrings.pinAction,
          onPressed: () => context.read<VaultBloc>().add(
            TogglePinVaultNotes(ids: selectedIds, isPinned: !allPinned),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, List<String> ids) async {
    final VaultBloc vaultBloc = context.read<VaultBloc>();
    final bool? confirmed = await DeleteConfirmationDialog.show(
      context: context,
      count: ids.length,
    );

    if (confirmed == true && !vaultBloc.isClosed) {
      vaultBloc.add(DeleteVaultNotes(ids));
    }
  }
}
