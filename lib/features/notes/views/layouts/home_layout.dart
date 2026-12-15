import 'package:flutter/material.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/views/components/notes_bottom_action_bar.dart';
import 'package:keysi_notes/features/notes/views/components/notes_selection_header.dart';
import 'package:keysi_notes/features/shared/views/layouts/app_sidebar_drawer.dart';

class HomeLayout extends StatelessWidget {
  final NotesState state;
  final Widget child;
  final String? selectedFolderId;
  final ValueChanged<String?> onFolderSelected;

  const HomeLayout({
    super.key,
    required this.state,
    required this.child,
    required this.onFolderSelected,
    this.selectedFolderId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      onDrawerChanged: (bool isOpened) {
        if (isOpened) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      drawer: AppSidebarDrawer(onFolderSelected: onFolderSelected),
      body: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              NotesSelectionHeader(state: state, folderId: selectedFolderId),
              Expanded(child: SafeArea(top: false, child: child)),
            ],
          ),
          if (state is NotesLoaded)
            NotesBottomActionBar(state: state as NotesLoaded),
        ],
      ),
    );
  }
}
