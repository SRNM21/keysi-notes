import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/keysi_dialog.dart';
import 'package:keysi_notes/features/folders/bloc/delete_countdown_cubit.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class FolderDeleteConfirmationDialog extends StatelessWidget {
  final List<String> selectedIds;

  const FolderDeleteConfirmationDialog({super.key, required this.selectedIds});

  static Future<void> show(
    BuildContext context, {
    required FoldersBloc foldersBloc,
    required List<String> selectedIds,
  }) {
    return KeysiDialog.showModalDialog<void>(
      context: context,
      builder: (_) => BlocProvider<FoldersBloc>.value(
        value: foldersBloc,
        child: FolderDeleteConfirmationDialog(selectedIds: selectedIds),
      ),
    );
  }

  void _deleteFolders(BuildContext context, {required bool deleteNotes}) {
    context.read<FoldersBloc>().add(
      DeleteFoldersEvent(selectedIds, deleteNotes: deleteNotes),
    );
    NavigationUtils.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocLayout<DeleteCountdownCubit, int>(
      create: (_) => DeleteCountdownCubit(),
      builder: (BuildContext context, int countdown) {
        final bool isDeleteEnabled = countdown == 0;

        return KeysiConfirmationDialog(
          title: AppStrings.deleteConfirmationTitle(
            selectedIds.length.pluralize(AppStrings.folderSingular),
          ),
          message: AppStrings.deleteFoldersWarning,
          actions: Column(
            spacing: AppStyle.s3,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              KeysiButton(
                isExpanded: true,
                variant: KButtonVariant.destructive,
                onPressed: isDeleteEnabled
                    ? () => _deleteFolders(context, deleteNotes: false)
                    : null,
                child: Text(
                  isDeleteEnabled
                      ? AppStrings.deleteFoldersKeepNotes
                      : AppStrings.deleteCountdownLabel(
                          AppStrings.deleteFoldersKeepNotes,
                          countdown,
                        ),
                ),
              ),
              KeysiButton(
                isExpanded: true,
                variant: KButtonVariant.destructiveSolid,
                onPressed: isDeleteEnabled
                    ? () => _deleteFolders(context, deleteNotes: true)
                    : null,
                child: Text(
                  isDeleteEnabled
                      ? AppStrings.deleteFoldersAndNotes
                      : AppStrings.deleteCountdownLabel(
                          AppStrings.deleteFoldersAndNotes,
                          countdown,
                        ),
                ),
              ),
              KeysiButton(
                isExpanded: true,
                variant: KButtonVariant.secondary,
                onPressed: () => NavigationUtils.pop(context),
                child: const Text(AppStrings.cancelAction),
              ),
            ],
          ),
        );
      },
    );
  }
}
