import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DividerBlockTile extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onDelete;

  const DividerBlockTile({
    super.key,
    required this.isSelected,
    required this.onSelect,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color lineColor = isSelected ? colors.secondary : colors.outline;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSelect,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.editorDividerHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppStyle.s2),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  height: AppDimensions.editorDividerThickness,
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: AppStyle.borderRadiusPill,
                  ),
                ),
              ),
              if (isSelected)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: AppStyle.s2),
                  child: Tooltip(
                    message: AppStrings.removeDividerTooltip,
                    child: InkWell(
                      canRequestFocus: false,
                      onTap: onDelete,
                      borderRadius: AppStyle.borderRadiusPill,
                      child: Padding(
                        padding: const EdgeInsets.all(AppStyle.s1),
                        child: Icon(
                          LucideIcons.x600,
                          size: AppStyle.iconSizeXS,
                          color: colors.secondary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
