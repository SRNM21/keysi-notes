import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_all_day_row.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_form_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_selector_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderScheduleCard extends StatelessWidget {
  final bool isAllDay;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final String? dateTimeError;
  final Color? backgroundColor;
  final ValueChanged<bool> onAllDayChanged;
  final VoidCallback onPickAllDayDate;
  final VoidCallback onPickFromDateTime;
  final VoidCallback onPickToDateTime;

  const ReminderScheduleCard({
    super.key,
    required this.isAllDay,
    required this.startDateTime,
    required this.endDateTime,
    required this.dateTimeError,
    this.backgroundColor,
    required this.onAllDayChanged,
    required this.onPickAllDayDate,
    required this.onPickFromDateTime,
    required this.onPickToDateTime,
  });

  @override
  Widget build(BuildContext context) {
    return ReminderFormCard(
      backgroundColor: backgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ReminderAllDayRow(isAllDay: isAllDay, onChanged: onAllDayChanged),
          const KeysiDivider(),
          if (isAllDay)
            ReminderSelectorRow(
              rowKey: const Key(AppStrings.allDayDateButtonKey),
              icon: LucideIcons.calendar600,
              label: AppStrings.dateLabel,
              value: GDateFormat.fullDate(startDateTime),
              onTap: onPickAllDayDate,
            )
          else ...<Widget>[
            ReminderSelectorRow(
              rowKey: const Key(AppStrings.fromDateTimeButtonKey),
              icon: LucideIcons.calendarClock600,
              label: AppStrings.fromLabel,
              value: GDateFormat.scheduleDateTime(startDateTime),
              onTap: onPickFromDateTime,
            ),
            const KeysiDivider(),
            ReminderSelectorRow(
              rowKey: const Key(AppStrings.toDateTimeButtonKey),
              icon: LucideIcons.calendarClock600,
              label: AppStrings.toLabel,
              value: GDateFormat.scheduleDateTime(endDateTime),
              onTap: onPickToDateTime,
            ),
            if (dateTimeError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppStyle.s4,
                  0,
                  AppStyle.s4,
                  AppStyle.s3,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    dateTimeError!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
