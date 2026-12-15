import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderNotificationRow extends StatelessWidget {
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  const ReminderNotificationRow({
    super.key,
    required this.isEnabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return InkWell(
      onTap: () => onChanged(!isEnabled),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s4,
          vertical: AppStyle.s2,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              isEnabled ? LucideIcons.bellRing600 : LucideIcons.bellOff600,
              size: AppDimensions.reminderActionIconSize,
              color: colors.primary,
            ),
            const SizedBox(width: AppStyle.s3),
            Expanded(
              child: Text(
                AppStrings.reminderAlarmLabel,
                style: context.textTheme.labelLarge,
              ),
            ),
            Switch(
              key: const Key(AppStrings.reminderAlarmSwitchKey),
              value: isEnabled,
              activeThumbColor: colors.onSecondary,
              activeTrackColor: colors.secondary,
              inactiveThumbColor: colors.onSurfaceVariant,
              inactiveTrackColor: colors.surfaceContainer,
              trackOutlineColor: WidgetStatePropertyAll<Color>(
                isEnabled ? Colors.transparent : colors.outline,
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
