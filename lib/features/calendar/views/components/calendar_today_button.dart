import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class CalendarTodayButton extends StatelessWidget {
  final VoidCallback onTap;

  const CalendarTodayButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return KeysiButton(
      variant: KButtonVariant.secondary,
      size: KButtonSize.small,
      isPill: true,
      tooltip: AppStrings.jumpToTodayTooltip,
      constraints: const BoxConstraints(
        minHeight: AppDimensions.calendarNavButtonSize,
        maxHeight: AppDimensions.calendarNavButtonSize,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingCozy,
      ),
      onPressed: onTap,
      child: const Text(AppStrings.todayLabel),
    );
  }
}
