import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class CalendarNavButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const CalendarNavButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KeysiIconButton(
      tooltip: tooltip,
      icon: icon,
      variant: KButtonVariant.secondary,
      shape: KIconButtonShape.circle,
      size: KButtonSize.small,
      iconSize: AppDimensions.reminderActionIconSize,
      buttonSize: AppDimensions.calendarNavButtonSize,
      padding: EdgeInsets.zero,
      onPressed: onTap,
    );
  }
}
