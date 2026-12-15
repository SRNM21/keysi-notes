import 'package:flutter/material.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/views/components/folder_bottom_action_bar.dart';
import 'package:keysi_notes/features/folders/views/components/folders_selection_header.dart';

class FoldersLayout extends StatelessWidget {
  final FoldersState state;
  final Widget child;

  const FoldersLayout({super.key, required this.state, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              FoldersSelectionHeader(state: state),
              Expanded(child: SafeArea(top: false, child: child)),
            ],
          ),
          if (state is FoldersLoaded)
            FolderBottomActionBar(state: state as FoldersLoaded),
        ],
      ),
    );
  }
}
