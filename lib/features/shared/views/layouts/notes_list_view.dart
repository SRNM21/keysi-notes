import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/views/components/empty_note_display.dart';
import 'package:keysi_notes/features/shared/views/components/note_item.dart';

class NotesListView extends StatelessWidget {
  final NotesLoaded? state;
  final List<Note> notes;
  final ScrollController controller;
  final String searchQuery;
  final Map<String, String> folderNames;
  final Widget? emptyWidget;
  final ValueChanged<Note>? onNoteTap;
  final ValueChanged<Note>? onNoteLongPress;
  final Set<String> selectedIds;
  final bool? isSelectionMode;
  final bool showFolderLabel;

  const NotesListView({
    super.key,
    this.state,
    required this.notes,
    required this.controller,
    required this.searchQuery,
    this.folderNames = const <String, String>{},
    this.emptyWidget,
    this.onNoteTap,
    this.onNoteLongPress,
    this.selectedIds = const <String>{},
    this.isSelectionMode,
    this.showFolderLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            controller: controller,
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: emptyWidget ?? const EmptyNoteDisplay(),
            ),
          );
        },
      );
    }

    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppStyle.s5,
        0,
        AppStyle.s5,
        AppStyle.s14 + bottomInset,
      ),
      itemCount: notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppStyle.s3),
      itemBuilder: (BuildContext context, int index) {
        final Note note = notes[index];
        final bool isSelected = state != null
            ? state!.selectedIds.contains(note.id)
            : selectedIds.contains(note.id);
        final bool inSelectionMode =
            isSelectionMode ??
            (state != null ? state!.isSelectionMode : selectedIds.isNotEmpty);

        return NoteItem(
          key: ValueKey<String>(note.id),
          state: state,
          note: note,
          matchCount: searchQuery.isEmpty
              ? 0
              : NoteUtils.countMatches(note: note, query: searchQuery),
          folderName: note.folderId == null ? null : folderNames[note.folderId],
          onTap: onNoteTap,
          onLongPress: onNoteLongPress,
          isSelected: isSelected,
          isSelectionMode: inSelectionMode,
          showFolderLabel: showFolderLabel,
        );
      },
    );
  }
}
