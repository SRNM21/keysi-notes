import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/folders/views/components/folder_item.dart';
import 'package:keysi_notes/features/folders/views/components/folder_name_dialog.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FolderList extends StatelessWidget {
  final FoldersLoaded state;

  const FolderList({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final List<Folder> folders = <Folder>[
      FolderUtils.createAllFolder(state.totalNoteCount),
      ...state.folders,
    ];

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppStyle.s5,
        AppStyle.s3,
        AppStyle.s5,
        AppStyle.s14,
      ),
      itemCount: folders.length + (state.isSelectionMode ? 0 : 1),
      separatorBuilder: (_, _) => const SizedBox(height: AppStyle.s3),
      itemBuilder: (BuildContext context, int index) {
        if (index < folders.length) {
          final Folder folder = folders[index];
          return FolderItem(
            key: ValueKey<String>(folder.id),
            state: state,
            folder: folder,
          );
        }

        return SizedBox(
          height: AppDimensions.folderItemHeight,
          child: KeysiButton(
            isExpanded: true,
            prefixIcon: const Icon(LucideIcons.plus600),
            onPressed: () => unawaited(
              FolderNameDialog.show(
                context,
                foldersBloc: context.read<FoldersBloc>(),
              ),
            ),
            child: const Text(AppStrings.newFolderTitle),
          ),
        );
      },
    );
  }
}
