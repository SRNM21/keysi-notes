import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class FolderListView extends StatefulWidget {
  final FoldersLoaded state;
  final String? selectedFolderId;
  final ValueChanged<String?> onFolderSelected;
  final double height;

  const FolderListView({
    super.key,
    required this.state,
    required this.selectedFolderId,
    required this.onFolderSelected,
    this.height = AppDimensions.folderItemHeight,
  });

  @override
  State<FolderListView> createState() => _FolderListViewState();
}

class _FolderListViewState extends State<FolderListView> {
  final ScrollController _scrollController = ScrollController();
  final Map<String?, GlobalKey> _folderKeys = <String?, GlobalKey>{};

  GlobalKey _getFolderKey(String? folderId) {
    return _folderKeys.putIfAbsent(folderId, GlobalKey.new);
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusSelectedFolder();
    });
  }

  @override
  void didUpdateWidget(covariant FolderListView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.state.folders != widget.state.folders) {
      final Set<String?> activeIds = <String?>{
        null,
        ...widget.state.folders.map((Folder folder) => folder.id),
      };
      _folderKeys.removeWhere((String? id, _) => !activeIds.contains(id));
    }

    if (oldWidget.selectedFolderId != widget.selectedFolderId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusSelectedFolder();
      });
    }
  }

  void _focusSelectedFolder() {
    if (!mounted) {
      return;
    }

    final BuildContext? folderContext = _getFolderKey(
      widget.selectedFolderId,
    ).currentContext;

    if (folderContext == null) {
      return;
    }

    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDimensions.scrollAnimationDuration;

    Scrollable.ensureVisible(
      folderContext,
      alignment: AppDimensions.scrollAlignmentCenter,
      duration: duration,
      curve: AppDimensions.scrollAnimationCurve,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Folder> folders = widget.state.folders;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: double.infinity,
        minHeight: widget.height,
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppStyle.s5),
        child: Row(
          spacing: AppStyle.s3,
          children: <Widget>[
            KeysiChoiceChip(
              key: _getFolderKey(null),
              label: AppStrings.allFoldersLabel,
              isSelected: widget.selectedFolderId == null,
              onTap: () => widget.onFolderSelected(null),
            ),
            for (final Folder folder in folders)
              KeysiChoiceChip(
                key: _getFolderKey(folder.id),
                label: folder.name,
                isSelected: widget.selectedFolderId == folder.id,
                onTap: () => widget.onFolderSelected(folder.id),
              ),
          ],
        ),
      ),
    );
  }
}
