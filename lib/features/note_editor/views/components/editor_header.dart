import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/utils/editor_folder_utils.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EditorHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMove;

  const EditorHeader({super.key, required this.onBack, required this.onMove});

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s3,
      ),
      leading: HeaderIconButton(
        tooltip: AppStrings.backTooltip,
        icon: LucideIcons.arrowLeft600,
        onPressed: onBack,
      ),
      titleWidget: const _EditorFolderTitle(),
      trailing: _EditorMoveButton(onMove: onMove),
    );
  }
}

class _EditorFolderTitle extends StatelessWidget {
  const _EditorFolderTitle();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NoteEditorBloc, NoteEditorState>(
      buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
          prev.folderId != curr.folderId ||
          prev.folderName != curr.folderName ||
          prev.isPrivate != curr.isPrivate,
      builder: (BuildContext context, NoteEditorState editorState) {
        return BlocBuilder<FoldersBloc, FoldersState>(
          builder: (BuildContext context, FoldersState foldersState) {
            final String title = EditorFolderUtils.resolveTitle(
              editorState: editorState,
              foldersState: foldersState,
            );

            return Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge?.copyWith(
                color: context.colors.primary,
              ),
            );
          },
        );
      },
    );
  }
}

class _EditorMoveButton extends StatelessWidget {
  final VoidCallback onMove;

  const _EditorMoveButton({required this.onMove});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NoteEditorBloc, NoteEditorState>(
      buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
          prev.isMoving != curr.isMoving || prev.isPrivate != curr.isPrivate,
      builder: (BuildContext context, NoteEditorState state) {
        if (state.isPrivate) {
          return const SizedBox(
            width: AppDimensions.headerActionPlaceholderWidth,
          );
        }

        return HeaderIconButton(
          tooltip: AppStrings.moveTooltip,
          icon: LucideIcons.folderInput600,
          onPressed: state.isMoving ? null : onMove,
        );
      },
    );
  }
}
