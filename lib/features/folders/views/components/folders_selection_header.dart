import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:keysi_notes/features/shared/views/components/selection_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FoldersSelectionHeader extends StatelessWidget {
  final FoldersState state;

  const FoldersSelectionHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final FoldersLoaded? loadedState = state is FoldersLoaded
        ? state as FoldersLoaded
        : null;

    return SelectionHeader(
      isSelectionMode: loadedState?.isSelectionMode ?? false,
      selectedCount: loadedState?.selectedIds.length ?? 0,
      onClearSelection: () =>
          context.read<FoldersBloc>().add(const ClearSelection()),
      onSelectAll: () =>
          context.read<FoldersBloc>().add(const SelectAllFolders()),
      defaultHeader: AppPageHeader(
        leading: HeaderIconButton(
          tooltip: AppStrings.backTooltip,
          icon: LucideIcons.arrowLeft600,
          onPressed: () => NavigationUtils.pop(context),
        ),
        title: AppStrings.foldersHeaderTitle,
      ),
    );
  }
}
