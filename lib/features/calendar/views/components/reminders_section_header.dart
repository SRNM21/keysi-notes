import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class RemindersSectionHeader extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onAddReminder;

  const RemindersSectionHeader({
    super.key,
    required this.selectedDate,
    required this.onAddReminder,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String formattedDate = GDateFormat.shortWeekdayDate(selectedDate);

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                AppStrings.calendarRemindersTitle,
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: AppStyle.s1),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    CalendarDateUtils.getRelativeDateString(selectedDate),
                    style: context.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    '${AppStrings.relativeDateSeparator}$formattedDate',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppStyle.s3),
        KeysiButton(
          variant: KButtonVariant.outline,
          size: KButtonSize.small,
          isPill: true,
          padding: const EdgeInsets.symmetric(
            horizontal: AppStyle.s4,
            vertical: AppStyle.s3,
          ),
          onPressed: onAddReminder,
          child: const Text(AppStrings.calendarAddReminderButtonText),
        ),
      ],
    );
  }
}
