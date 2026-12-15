import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class PinInput extends StatelessWidget {
  final int length;
  final int enteredDigits;

  const PinInput({super.key, required this.length, required this.enteredDigits})
    : assert(length > 0);

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Semantics(
      label: AppStrings.pinProgressSemantics(enteredDigits, length),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppStyle.s4,
        children: List<Widget>.generate(length, (int index) {
          final bool isFilled = index < enteredDigits;
          final double dotSize = isFilled
              ? AppDimensions.pinDotFilledSize
              : AppDimensions.pinDotEmptySize;

          return SizedBox(
            width: AppDimensions.pinDotFilledSize,
            height: AppDimensions.pinDotFilledSize,
            child: Center(
              child: AnimatedContainer(
                duration: AppDimensions.shortAnimationDuration,
                curve: AppDimensions.pinDotAnimationCurve,
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFilled ? colors.primary : colors.surface,
                  border: Border.all(
                    color: isFilled ? colors.primary : colors.tertiary,
                    width: AppDimensions.borderWidthPinDot,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
