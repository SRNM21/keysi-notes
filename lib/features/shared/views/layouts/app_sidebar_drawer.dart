import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/views/layouts/sidebar.dart';

class AppSidebarDrawer extends StatelessWidget {
  final ValueChanged<String?> onFolderSelected;

  const AppSidebarDrawer({super.key, required this.onFolderSelected});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FoldersBloc, FoldersState>(
      builder: (BuildContext context, FoldersState foldersState) {
        final List<Folder> folders = foldersState is FoldersLoaded
            ? foldersState.folders
            : const <Folder>[];

        return Sidebar(folders: folders, onFolderSelected: onFolderSelected);
      },
    );
  }
}
