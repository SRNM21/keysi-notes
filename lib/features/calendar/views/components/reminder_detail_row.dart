import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ReminderDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ReminderDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s4,
        vertical: AppDimensions.spacingCozy,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppStyle.s3,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: AppStyle.s1),
            child: ExcludeSemantics(
              child: Icon(
                icon,
                size: AppDimensions.reminderActionIconSize,
                color: colors.primary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: AppStyle.s1,
              children: <Widget>[
                Text(
                  label,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
