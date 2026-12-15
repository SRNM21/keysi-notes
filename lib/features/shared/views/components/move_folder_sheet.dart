import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/utils/folder_utils.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/error_banner.dart';
import 'package:keysi_notes/features/shared/views/components/folder_row_card.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MoveFolderSheet extends StatelessWidget {
  final ValueChanged<String?> onFolderSelected;

  const MoveFolderSheet({super.key, required this.onFolderSelected});

  static Future<void> show({
    required BuildContext context,
    required ValueChanged<String?> onFolderSelected,
  }) {
    return KeysiSheet.show<void>(
      context: context,
      isScrollControlled: false,
      builder: (BuildContext sheetContext) {
        return MoveFolderSheet(onFolderSelected: onFolderSelected);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FoldersBloc, FoldersState>(
      builder: (BuildContext context, FoldersState state) {
        if (state is FoldersLoading || state is FoldersInitial) {
          return const SizedBox(
            height: AppDimensions.moveSheetPlaceholderHeight,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is FoldersError) {
          return SizedBox(
            height: AppDimensions.moveSheetPlaceholderHeight,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppStyle.s5),
                child: ErrorBanner(message: state.message),
              ),
            ),
          );
        }

        if (state is! FoldersLoaded) {
          return const SizedBox.shrink();
        }

        final Folder allFolder = FolderUtils.createAllFolder(
          state.totalNoteCount,
        );

        return KeysiSheet(
          avoidKeyboard: false,
          header: KeysiModalHeader(
            icon: LucideIcons.folderInput600,
            title: AppStrings.moveToFolderTitle,
            onClose: () => NavigationUtils.pop(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppStyle.s3,
            children: <Widget>[
              _MoveFolderOptionItem(
                folder: allFolder,
                onTap: () => _select(context, null),
              ),
              ...state.folders.map(
                (Folder folder) => _MoveFolderOptionItem(
                  folder: folder,
                  onTap: () => _select(context, folder.id),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _select(BuildContext context, String? folderId) {
    NavigationUtils.pop(context);
    onFolderSelected(folderId);
  }
}

class _MoveFolderOptionItem extends StatelessWidget {
  final Folder folder;
  final VoidCallback onTap;

  const _MoveFolderOptionItem({required this.folder, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FolderRowCard(
      folder: folder,
      onTap: onTap,
      borderRadius: AppStyle.borderRadiusXL,
      borderWidth: AppDimensions.borderWidthMedium,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s4,
        vertical: AppStyle.s3,
      ),
    );
  }
}
