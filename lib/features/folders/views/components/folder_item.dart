import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/views/components/folder_row_card.dart';
import 'package:keysi_notes/features/shared/views/components/item_checker.dart';

class FolderItem extends StatelessWidget {
  final FoldersLoaded state;
  final Folder folder;

  const FolderItem({super.key, required this.state, required this.folder});

  bool get _isSelectable => folder.id != AppStrings.allFolderId;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = state.selectedIds.contains(folder.id);
    final bool isSelectionMode = state.isSelectionMode;

    return FolderRowCard(
      folder: folder,
      isSelected: isSelected,
      onTap: () => _handleTap(context),
      onLongPress: () => _handleLongPress(context),
      trailing: isSelectionMode && _isSelectable
          ? ItemChecker(isSelected: isSelected)
          : null,
    );
  }

  void _handleTap(BuildContext context) {
    if (state.isSelectionMode) {
      _toggleSelection(context);
      return;
    }

    context.go(AppRoutes.homeWithFolder(folder.id));
  }

  void _handleLongPress(BuildContext context) {
    if (!_isSelectable) {
      return;
    }

    _toggleSelection(context);
  }

  void _toggleSelection(BuildContext context) {
    if (!_isSelectable) {
      return;
    }

    context.read<FoldersBloc>().add(ToggleFolderSelection(folder.id));
  }
}
