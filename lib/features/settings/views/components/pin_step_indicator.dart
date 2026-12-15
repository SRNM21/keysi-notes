import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class PinStepIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;

  const PinStepIndicator({
    super.key,
    required this.totalSteps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppStyle.s2,
      children: List<Widget>.generate(totalSteps, (int index) {
        final bool isActive = index == currentStep;
        final bool isCompleted = index < currentStep;

        return AnimatedContainer(
          duration: AppDimensions.shortAnimationDuration,
          curve: AppDimensions.defaultAnimationCurve,
          height: AppDimensions.pinStepIndicatorHeight,
          width: isActive
              ? AppDimensions.pinStepIndicatorActiveWidth
              : AppDimensions.pinStepIndicatorInactiveWidth,
          decoration: BoxDecoration(
            borderRadius: AppStyle.borderRadiusPill,
            color: isActive
                ? colors.primary
                : isCompleted
                ? colors.secondary
                : colors.outline,
          ),
        );
      }),
    );
  }
}
