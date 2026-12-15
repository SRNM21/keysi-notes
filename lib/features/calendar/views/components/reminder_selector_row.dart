import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderSelectorRow extends StatelessWidget {
  final Key rowKey;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const ReminderSelectorRow({
    super.key,
    required this.rowKey,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return InkWell(
      key: rowKey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s4,
          vertical: AppStyle.s4,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: AppDimensions.reminderActionIconSize,
              color: colors.primary,
            ),
            const SizedBox(width: AppStyle.s3),
            Text(label, style: context.textTheme.labelLarge),
            const SizedBox(width: AppStyle.s3),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.secondary,
                ),
              ),
            ),
            const SizedBox(width: AppStyle.s2),
            Icon(
              LucideIcons.chevronRight600,
              size: AppStyle.iconSizeXS,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
