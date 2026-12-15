import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_assets.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ItemPinIndicator extends StatelessWidget {
  final bool isPinned;
  final Widget item;

  const ItemPinIndicator({
    super.key,
    required this.isPinned,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    if (!isPinned) {
      return item;
    }

    final int cacheWidth =
        (AppStyle.iconSizeMD * MediaQuery.devicePixelRatioOf(context)).round();

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        item,
        Positioned(
          top: 0,
          right: 0,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: AppDimensions.pinRibbonRotationAngle,
              child: Image.asset(
                AppAssets.pinRibbon,
                width: AppStyle.iconSizeMD,
                cacheWidth: cacheWidth > 0 ? cacheWidth : null,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
