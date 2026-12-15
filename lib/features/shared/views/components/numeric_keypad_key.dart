import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NumericKeypadKey extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  const NumericKeypadKey({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppDimensions.keypadKeySize * AppDimensions.keypadKeyWidthFactor,
      height: AppDimensions.keypadKeySize,
      child: _buildKeyButton(context),
    );
  }

  Widget _buildKeyButton(BuildContext context) {
    if (label == AppStrings.keypadBackspaceKey) {
      return KeysiButton(
        tooltip: AppStrings.backspaceTooltip,
        semanticsLabel: AppStrings.backspaceTooltip,
        onPressed: enabled ? onPressed : null,
        child: const Icon(LucideIcons.delete600, size: AppStyle.iconSizeMD),
      );
    }

    if (label == AppStrings.keypadClearKey) {
      return KeysiButton(
        variant: KButtonVariant.tonal,
        tooltip: AppStrings.clearKeypadTooltip,
        semanticsLabel: AppStrings.clearKeypadTooltip,
        onPressed: enabled ? onPressed : null,
        child: Text(
          AppStrings.keypadClearKey,
          style: context.textTheme.titleSmall,
        ),
      );
    }

    return KeysiButton(
      variant: KButtonVariant.secondary,
      onPressed: enabled ? onPressed : null,
      child: Text(
        label,
        style: context.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w500,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
