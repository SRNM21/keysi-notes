import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ItemSelectionIndicator extends StatelessWidget {
  final bool isSelected;
  final Widget item;
  final BorderRadius? borderRadius;

  const ItemSelectionIndicator({
    super.key,
    required this.isSelected,
    required this.item,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    if (!isSelected) {
      return item;
    }

    final ColorScheme colors = context.colors;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        item,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius ?? AppStyle.borderRadiusXXL,
                border: Border.all(
                  color: colors.secondary,
                  width: AppDimensions.borderWidthSelection,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
