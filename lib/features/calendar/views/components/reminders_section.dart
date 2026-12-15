import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_empty_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_item_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminders_section_header.dart';

class RemindersSection extends StatelessWidget {
  final DateTime selectedDate;
  final List<CalendarReminder> reminders;
  final VoidCallback onAddReminder;
  final ValueChanged<CalendarReminder> onReminderTap;

  const RemindersSection({
    super.key,
    required this.selectedDate,
    required this.reminders,
    required this.onAddReminder,
    required this.onReminderTap,
  });

  static String getRelativeDateString(DateTime targetDate) =>
      CalendarDateUtils.getRelativeDateString(targetDate);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RemindersSectionHeader(
            selectedDate: selectedDate,
            onAddReminder: onAddReminder,
          ),
          const SizedBox(height: AppStyle.s4),
          if (reminders.isEmpty)
            const ReminderEmptyCard()
          else
            Column(
              children: reminders
                  .map(
                    (CalendarReminder reminder) => ReminderItemCard(
                      reminder: reminder,
                      selectedDate: selectedDate,
                      onTap: () => onReminderTap(reminder),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}
