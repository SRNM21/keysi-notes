import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderAllDayRow extends StatelessWidget {
  final bool isAllDay;
  final ValueChanged<bool> onChanged;

  const ReminderAllDayRow({
    super.key,
    required this.isAllDay,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return InkWell(
      key: const Key(AppStrings.allDayRowKey),
      onTap: () => onChanged(!isAllDay),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s4,
          vertical: AppStyle.s3,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              LucideIcons.sun600,
              size: AppDimensions.reminderActionIconSize,
              color: colors.primary,
            ),
            const SizedBox(width: AppStyle.s3),
            Text(AppStrings.allDayLabel, style: context.textTheme.labelLarge),
            const Spacer(),
            Checkbox(
              key: const Key(AppStrings.allDayCheckboxKey),
              value: isAllDay,
              activeColor: colors.secondary,
              checkColor: colors.onSecondary,
              side: BorderSide(
                color: colors.secondary,
                width: AppDimensions.borderWidthCard,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppStyle.borderRadiusSM,
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: (bool? checked) {
                if (checked != null) {
                  onChanged(checked);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
