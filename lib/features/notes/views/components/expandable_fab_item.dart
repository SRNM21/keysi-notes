import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class ExpandableFabItem {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const ExpandableFabItem({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
}

class ExpandingActionButton extends StatelessWidget {
  final Animation<double> slideAnimation;
  final ExpandableFabItem item;
  final VoidCallback onClose;

  const ExpandingActionButton({
    super.key,
    required this.slideAnimation,
    required this.item,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Animation<Offset> slide = Tween<Offset>(
      begin: const Offset(AppDimensions.fabSlideBeginX, 0),
      end: Offset.zero,
    ).animate(slideAnimation);

    return FadeTransition(
      opacity: slideAnimation,
      child: SlideTransition(
        position: slide,
        child: KeysiButton(
          isPill: true,
          padding: const EdgeInsets.symmetric(
            horizontal: AppStyle.s6,
            vertical: AppStyle.s4,
          ),
          style: ButtonStyle(
            side: WidgetStatePropertyAll<BorderSide>(
              BorderSide(
                color: colors.onSecondary.withValues(
                  alpha: AppDimensions.alphaFabItemBorder,
                ),
                width: AppDimensions.borderWidthSubtle,
              ),
            ),
          ),
          prefixIcon: Icon(item.icon),
          onPressed: () {
            onClose();
            item.onPressed();
          },
          child: Text(item.label),
        ),
      ),
    );
  }
}
