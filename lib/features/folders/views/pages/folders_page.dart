import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/views/components/folder_list.dart';
import 'package:keysi_notes/features/folders/views/layouts/folders_layout.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/shared/views/layouts/scrollable_state_placeholder.dart';

class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FoldersBloc, FoldersState>(
      listenWhen: (FoldersState previous, FoldersState current) =>
          previous is FoldersLoaded &&
          current is FoldersLoaded &&
          current.folders.length < previous.folders.length,
      listener: (BuildContext context, FoldersState state) {
        final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
        if (notesBloc != null && !notesBloc.isClosed) {
          notesBloc.add(const LoadNotes());
        }
      },
      builder: (BuildContext context, FoldersState state) {
        return FoldersLayout(
          state: state,
          child: _FoldersPageContent(state: state),
        );
      },
    );
  }
}

class _FoldersPageContent extends StatelessWidget {
  final FoldersState state;

  const _FoldersPageContent({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state is FoldersInitial || state is FoldersLoading) {
      return const ScrollableStatePlaceholder(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state is FoldersError) {
      final FoldersError errorState = state as FoldersError;
      return ScrollableStatePlaceholder(
        child: Center(child: Text(AppStrings.errorPrefix(errorState.message))),
      );
    }

    if (state is FoldersLoaded) {
      return FolderList(state: state as FoldersLoaded);
    }

    return const ScrollableStatePlaceholder(child: SizedBox.shrink());
  }
}
