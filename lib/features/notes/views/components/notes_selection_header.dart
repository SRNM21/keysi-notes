import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/notes.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/selection_header.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_menu_button.dart';

class NotesSelectionHeader extends StatelessWidget {
  final String? folderId;
  final NotesState state;

  const NotesSelectionHeader({super.key, this.folderId, required this.state});

  @override
  Widget build(BuildContext context) {
    final NotesLoaded? loadedState = state is NotesLoaded
        ? state as NotesLoaded
        : null;

    return SelectionHeader(
      isSelectionMode: loadedState?.isSelectionMode ?? false,
      selectedCount: loadedState?.selectedIds.length ?? 0,
      onClearSelection: () => context.notesBloc.add(const ClearSelection()),
      onSelectAll: () => context.notesBloc.add(
        SelectAllNotes(folderId ?? AppStrings.allFolderId),
      ),
      defaultHeader: const AppPageHeader(
        leading: SidebarMenuButton(),
        title: AppStrings.appTitle,
      ),
    );
  }
}
