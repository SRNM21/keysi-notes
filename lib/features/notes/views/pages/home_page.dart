import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/extensions/notes.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/views/components/expandable_fab.dart';
import 'package:keysi_notes/features/notes/views/components/expandable_fab_item.dart';
import 'package:keysi_notes/features/notes/views/layouts/folder_list_view.dart';
import 'package:keysi_notes/features/notes/views/layouts/home_layout.dart';
import 'package:keysi_notes/features/shared/views/components/empty_note_display.dart';
import 'package:keysi_notes/features/shared/views/layouts/collapsible_search_list_layout.dart';
import 'package:keysi_notes/features/shared/views/layouts/notes_list_view.dart';
import 'package:keysi_notes/features/shared/views/layouts/scrollable_state_placeholder.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HomePage extends StatefulWidget {
  final String? selectedFolderId;

  const HomePage({super.key, this.selectedFolderId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.notesBloc.add(SelectNotesFolder(widget.selectedFolderId));
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedFolderId != widget.selectedFolderId) {
      context.notesBloc.add(SelectNotesFolder(widget.selectedFolderId));
    }
  }

  static bool _folderMembershipChanged(
    List<Note> previous,
    List<Note> current,
  ) {
    if (previous.length != current.length) {
      return true;
    }

    final Map<String, String?> prevMap = <String, String?>{
      for (final Note note in previous) note.id: note.folderId,
    };
    for (final Note note in current) {
      if (!prevMap.containsKey(note.id) || prevMap[note.id] != note.folderId) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotesBloc, NotesState>(
      listenWhen: (NotesState previous, NotesState current) {
        if (previous is NotesLoaded && current is NotesEmpty) {
          return true;
        }
        if (previous is NotesLoaded && current is NotesLoaded) {
          return _folderMembershipChanged(previous.notes, current.notes);
        }
        return false;
      },
      listener: (BuildContext context, NotesState state) {
        final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();
        if (foldersBloc != null && !foldersBloc.isClosed) {
          foldersBloc.add(const LoadFolders());
        }
      },
      builder: (BuildContext context, NotesState notesState) {
        final bool isSelectionMode =
            notesState is NotesLoaded && notesState.isSelectionMode;
        final String? selectedFolderId = notesState is NotesLoaded
            ? notesState.selectedFolderId
            : widget.selectedFolderId;

        return HomeLayout(
          state: notesState,
          selectedFolderId: selectedFolderId,
          onFolderSelected: (String? folderId) {
            context.notesBloc.add(SelectNotesFolder(folderId));
          },
          child: ExpandableFab(
            visible: !isSelectionMode,
            icon: LucideIcons.plus600,
            children: <ExpandableFabItem>[
              ExpandableFabItem(
                icon: LucideIcons.notebookText600,
                label: AppStrings.newNoteAction,
                onPressed: () => context.push(AppRoutes.newNote(NoteType.text)),
              ),
              ExpandableFabItem(
                icon: LucideIcons.clipboardList600,
                label: AppStrings.newListAction,
                onPressed: () => context.push(AppRoutes.newNote(NoteType.list)),
              ),
            ],
            child: _HomePageContent(notesState: notesState),
          ),
        );
      },
    );
  }
}

class _HomePageContent extends StatelessWidget {
  final NotesState notesState;

  const _HomePageContent({required this.notesState});

  @override
  Widget build(BuildContext context) {
    if (notesState is NotesInitial || notesState is NotesLoading) {
      return const ScrollableStatePlaceholder(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (notesState is NotesError) {
      final NotesError errorState = notesState as NotesError;
      return ScrollableStatePlaceholder(
        child: Center(child: Text(AppStrings.errorPrefix(errorState.message))),
      );
    }

    if (notesState is NotesLoaded) {
      return _HomeLoadedBody(notesState: notesState as NotesLoaded);
    }

    if (notesState is NotesEmpty) {
      return const ScrollableStatePlaceholder(child: EmptyNoteDisplay());
    }

    return const ScrollableStatePlaceholder(child: SizedBox.shrink());
  }
}

class _HomeLoadedBody extends StatelessWidget {
  final NotesLoaded notesState;

  const _HomeLoadedBody({required this.notesState});

  @override
  Widget build(BuildContext context) {
    return CollapsibleSearchListLayout(
      scrollResetTrigger: notesState.selectedFolderId,
      onSearchChanged: (String query) {
        context.notesBloc.add(SearchNotes(query));
      },
      belowSearchBar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _HomeFolderFilterStrip(selectedFolderId: notesState.selectedFolderId),
          const SizedBox(height: AppStyle.s3),
        ],
      ),
      listBuilder: (BuildContext context, ScrollController scrollController) {
        return BlocBuilder<FoldersBloc, FoldersState>(
          buildWhen: (FoldersState previous, FoldersState current) {
            if (previous is FoldersLoaded && current is FoldersLoaded) {
              return previous.folders != current.folders;
            }
            return previous.runtimeType != current.runtimeType;
          },
          builder: (BuildContext context, FoldersState foldersState) {
            final Map<String, String> folderNames =
                foldersState is FoldersLoaded
                ? foldersState.folderNameMap
                : const <String, String>{};

            return NotesListView(
              state: notesState,
              notes: notesState.filteredNotes,
              controller: scrollController,
              searchQuery: notesState.searchQuery,
              folderNames: folderNames,
            );
          },
        );
      },
    );
  }
}

class _HomeFolderFilterStrip extends StatelessWidget {
  final String? selectedFolderId;

  const _HomeFolderFilterStrip({required this.selectedFolderId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FoldersBloc, FoldersState>(
      builder: (BuildContext context, FoldersState foldersState) {
        if (foldersState is FoldersLoaded) {
          return FolderListView(
            state: foldersState,
            selectedFolderId: selectedFolderId,
            onFolderSelected: (String? folderId) {
              context.notesBloc.add(SelectNotesFolder(folderId));
            },
          );
        }

        if (foldersState is FoldersError) {
          return Center(
            child: Text(AppStrings.errorPrefix(foldersState.message)),
          );
        }

        return const SizedBox(height: Config.folderItemHeight);
      },
    );
  }
}
