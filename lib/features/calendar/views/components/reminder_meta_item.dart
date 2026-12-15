import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ReminderMetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const ReminderMetaItem({
    super.key,
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color resolvedColor = color ?? context.colors.secondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: AppDimensions.reminderMetaIconSize,
          color: resolvedColor,
        ),
        const SizedBox(width: AppStyle.s2),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(color: resolvedColor),
        ),
      ],
    );
  }
}
