import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/views/components/empty_note_display.dart';
import 'package:keysi_notes/features/shared/views/layouts/collapsible_search_list_layout.dart';
import 'package:keysi_notes/features/shared/views/layouts/notes_list_view.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:keysi_notes/features/vault/views/components/vault_bottom_action_bar.dart';
import 'package:keysi_notes/features/vault/views/layouts/vault_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UnlockedVaultView extends StatelessWidget {
  final VaultUnlocked state;

  const UnlockedVaultView({super.key, required this.state});

  Future<void> _handleNoteTap(BuildContext context, Note note) async {
    final VaultBloc vaultBloc = context.read<VaultBloc>();

    if (state.isSelectionMode) {
      vaultBloc.add(ToggleVaultNoteSelection(note.id));
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    await context.push(NoteUtils.editRoute(note));
    if (!vaultBloc.isClosed) {
      vaultBloc.add(const LoadHiddenNotes());
    }
  }

  @override
  Widget build(BuildContext context) {
    final VaultBloc vaultBloc = context.read<VaultBloc>();
    final List<Note> filteredNotes = state.filteredNotes;

    return VaultLayout(
      isUnlocked: true,
      isSelectionMode: state.isSelectionMode,
      selectedCount: state.selectedIds.length,
      onClearSelection: () => vaultBloc.add(const ClearVaultSelection()),
      onSelectAll: () => vaultBloc.add(const SelectAllVaultNotes()),
      bottomBar: VaultBottomActionBar(state: state),
      child: CollapsibleSearchListLayout(
        spacing: AppStyle.s1,
        onSearchChanged: (String query) =>
            vaultBloc.add(SearchVaultNotes(query)),
        listBuilder: (BuildContext context, ScrollController scrollController) {
          final Widget emptyWidget = state.searchQuery.isNotEmpty
              ? EmptyNoteDisplay(
                  title: AppStrings.vaultNoSearchMatchTitle,
                  message: AppStrings.noPrivateNotesMatchMessage(
                    state.searchQuery,
                  ),
                  icon: LucideIcons.searchX600,
                )
              : const EmptyNoteDisplay(
                  title: AppStrings.vaultEmptyTitle,
                  message: AppStrings.vaultEmptyMessage,
                  icon: LucideIcons.folderLock600,
                );

          return NotesListView(
            notes: filteredNotes,
            controller: scrollController,
            searchQuery: state.searchQuery,
            emptyWidget: emptyWidget,
            onNoteTap: (Note note) => _handleNoteTap(context, note),
            onNoteLongPress: (Note note) =>
                vaultBloc.add(ToggleVaultNoteSelection(note.id)),
            selectedIds: state.selectedIds,
            isSelectionMode: state.isSelectionMode,
            showFolderLabel: false,
          );
        },
      ),
    );
  }
}
