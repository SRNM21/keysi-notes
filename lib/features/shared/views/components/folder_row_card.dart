import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/views/components/folder_count_badge.dart';
import 'package:keysi_notes/features/shared/views/components/folder_icon_box.dart';
import 'package:keysi_notes/features/shared/views/components/item_pin_indicator.dart';
import 'package:keysi_notes/features/shared/views/components/item_selection_indicator.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

class FolderRowCard extends StatelessWidget {
  final Folder folder;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget? trailing;
  final bool isSelected;
  final BorderRadius? borderRadius;
  final double borderWidth;
  final EdgeInsetsGeometry contentPadding;

  const FolderRowCard({
    super.key,
    required this.folder,
    required this.onTap,
    this.onLongPress,
    this.trailing,
    this.isSelected = false,
    this.borderRadius,
    this.borderWidth = AppDimensions.borderWidthDefault,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: AppStyle.s4,
      vertical: AppDimensions.spacingCozy,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius resolvedRadius =
        borderRadius ?? AppStyle.borderRadiusXXL;

    final Widget card = KeysiCard(
      borderRadius: resolvedRadius,
      borderWidth: borderWidth,
      padding: contentPadding,
      onTap: onTap,
      onLongPress: onLongPress,
      semanticSelected: isSelected,
      child: Row(
        spacing: AppStyle.s3,
        children: <Widget>[
          const FolderIconBox(),
          Expanded(
            child: Text(
              folder.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleSmall,
            ),
          ),
          trailing ?? FolderCountBadge(count: folder.noteCount),
        ],
      ),
    );

    return ItemPinIndicator(
      isPinned: folder.isPinned,
      item: ItemSelectionIndicator(
        isSelected: isSelected,
        borderRadius: resolvedRadius,
        item: card,
      ),
    );
  }
}
