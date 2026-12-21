import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/update/app_update_cubit.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/views/layouts/sidebar.dart';

class AppSidebarDrawer extends StatelessWidget {
  final ValueChanged<String?> onFolderSelected;

  const AppSidebarDrawer({super.key, required this.onFolderSelected});

  @override
  Widget build(BuildContext context) {
    final AppUpdateCubit? updateCubit = context.readOrNull<AppUpdateCubit>();

    return BlocBuilder<FoldersBloc, FoldersState>(
      buildWhen: (FoldersState previous, FoldersState current) {
        if (previous is FoldersLoaded && current is FoldersLoaded) {
          return previous.folders != current.folders;
        }
        return previous.runtimeType != current.runtimeType;
      },
      builder: (BuildContext context, FoldersState foldersState) {
        final List<Folder> folders = foldersState is FoldersLoaded
            ? foldersState.folders
            : const <Folder>[];

        if (updateCubit == null) {
          return Sidebar(folders: folders, onFolderSelected: onFolderSelected);
        }

        return BlocBuilder<AppUpdateCubit, AppUpdateState>(
          bloc: updateCubit,
          buildWhen: (AppUpdateState previous, AppUpdateState current) =>
              previous.hasAvailableUpdate != current.hasAvailableUpdate,
          builder: (BuildContext context, AppUpdateState updateState) {
            return Sidebar(
              folders: folders,
              onFolderSelected: onFolderSelected,
              hasAvailableUpdate: updateState.hasAvailableUpdate,
            );
          },
        );
      },
    );
  }
}
