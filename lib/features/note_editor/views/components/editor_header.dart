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
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EditorHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMove;
  final VoidCallback onUndo;
  final VoidCallback onRedo;

  const EditorHeader({
    super.key,
    required this.onBack,
    required this.onMove,
    required this.onUndo,
    required this.onRedo,
  });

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
      trailing: _EditorHeaderActions(
        onMove: onMove,
        onUndo: onUndo,
        onRedo: onRedo,
      ),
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
          buildWhen: (FoldersState previous, FoldersState current) {
            if (previous is FoldersLoaded && current is FoldersLoaded) {
              return previous.folders != current.folders;
            }
            return previous.runtimeType != current.runtimeType;
          },
          builder: (BuildContext context, FoldersState foldersState) {
            final String title = EditorFolderUtils.resolveTitle(
              editorState: editorState,
              foldersState: foldersState,
            );

            return Text(
              title,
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

class _EditorHeaderActions extends StatelessWidget {
  final VoidCallback onMove;
  final VoidCallback onUndo;
  final VoidCallback onRedo;

  const _EditorHeaderActions({
    required this.onMove,
    required this.onUndo,
    required this.onRedo,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NoteEditorBloc, NoteEditorState>(
      buildWhen: (NoteEditorState prev, NoteEditorState curr) =>
          prev.isMoving != curr.isMoving ||
          prev.isPrivate != curr.isPrivate ||
          prev.canUndo != curr.canUndo ||
          prev.canRedo != curr.canRedo,
      builder: (BuildContext context, NoteEditorState state) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppStyle.s2,
          children: <Widget>[
            _NonFocusingHeaderAction(
              tooltip: AppStrings.undoTooltip,
              icon: LucideIcons.undo2600,
              onPressed: state.canUndo ? onUndo : null,
            ),
            _NonFocusingHeaderAction(
              tooltip: AppStrings.redoTooltip,
              icon: LucideIcons.redo2600,
              onPressed: state.canRedo ? onRedo : null,
            ),
            if (!state.isPrivate)
              KeysiIconButton(
                tooltip: AppStrings.moveTooltip,
                icon: LucideIcons.folderInput600,
                size: KButtonSize.small,
                buttonSize: AppDimensions.editorHeaderActionSize,
                onPressed: state.isMoving ? null : onMove,
              ),
          ],
        );
      },
    );
  }
}

class _NonFocusingHeaderAction extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _NonFocusingHeaderAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: Focus(
        canRequestFocus: false,
        descendantsAreFocusable: false,
        child: KeysiIconButton(
          tooltip: tooltip,
          icon: icon,
          size: KButtonSize.small,
          buttonSize: AppDimensions.editorHeaderActionSize,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
