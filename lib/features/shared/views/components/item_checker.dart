import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ItemChecker extends StatelessWidget {
  final bool isSelected;

  const ItemChecker({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: AppDimensions.checkerAnimationDuration,
        width: AppDimensions.itemCheckerSize,
        height: AppDimensions.itemCheckerSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? colors.secondary : colors.surface,
          border: Border.all(
            color: isSelected ? colors.secondary : colors.outline,
            width: AppDimensions.borderWidthCheckbox,
          ),
        ),
        child: AnimatedSwitcher(
          duration: AppDimensions.shortAnimationDuration,
          child: isSelected
              ? Icon(
                  LucideIcons.check600,
                  key: const ValueKey<String>(AppStrings.checkerCheckedKey),
                  size: AppDimensions.checkerIconSize,
                  color: colors.onSecondary,
                )
              : const SizedBox.shrink(
                  key: ValueKey<String>(AppStrings.checkerEmptyKey),
                ),
        ),
      ),
    );
  }
}
