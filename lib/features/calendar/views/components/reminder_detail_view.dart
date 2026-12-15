import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_schedule_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_detail_row.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_form_card.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderDetailView extends StatelessWidget {
  final CalendarReminder reminder;
  final DateTime? occurrenceDate;
  final VoidCallback? onClose;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ReminderDetailView({
    super.key,
    required this.reminder,
    this.occurrenceDate,
    this.onClose,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final CalendarReminderStatus status = reminder.statusAt(
      occurrenceDate: occurrenceDate,
    );
    final IconData statusIcon = switch (status) {
      CalendarReminderStatus.completed => LucideIcons.circleCheck600,
      CalendarReminderStatus.ongoing => LucideIcons.clock600,
      CalendarReminderStatus.upcoming => LucideIcons.calendarClock600,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KeysiModalHeader(
          icon: LucideIcons.calendarDays600,
          title: AppStrings.eventDetailsTitle,
          onClose: onClose,
        ),
        Text(
          reminder.title,
          style: context.textTheme.titleMedium?.copyWith(
            color: status == CalendarReminderStatus.completed
                ? colors.onSurfaceVariant
                : colors.onSurface,
          ),
        ),
        const SizedBox(height: AppStyle.s4),
        ReminderFormCard(
          backgroundColor: colors.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ReminderDetailRow(
                icon: reminder.isAllDay
                    ? LucideIcons.sun600
                    : LucideIcons.clock600,
                label: AppStrings.scheduleLabel,
                value: ReminderScheduleUtils.formatDetailedSchedule(reminder),
              ),
              const KeysiDivider(),
              ReminderDetailRow(
                icon: LucideIcons.repeat600,
                label: AppStrings.repeatLabel,
                value: reminder.repeat.label,
              ),
              const KeysiDivider(),
              ReminderDetailRow(
                icon: reminder.isReminderEnabled
                    ? LucideIcons.bellRing600
                    : LucideIcons.bellOff600,
                label: AppStrings.reminderAlarmLabel,
                value: reminder.isReminderEnabled
                    ? AppStrings.alertOnLabel
                    : AppStrings.alertOffLabel,
              ),
              const KeysiDivider(),
              ReminderDetailRow(
                icon: LucideIcons.bell600,
                label: AppStrings.reminderLabel,
                value: reminder.isReminderEnabled
                    ? reminder.alert.displayLabel
                    : AppStrings.reminderAlertOffLabel,
              ),
              const KeysiDivider(),
              ReminderDetailRow(
                icon: statusIcon,
                label: AppStrings.statusLabel,
                value: status.label,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppStyle.s5),
        Row(
          spacing: AppStyle.s3,
          children: <Widget>[
            Expanded(
              child: KeysiButton(
                key: const Key(AppStrings.deleteReminderButtonKey),
                variant: KButtonVariant.destructive,
                prefixIcon: const Icon(
                  LucideIcons.trash2600,
                  size: AppDimensions.reminderActionIconSize,
                ),
                onPressed: onDelete,
                child: const Text(AppStrings.deleteAction),
              ),
            ),
            Expanded(
              child: KeysiButton(
                key: const Key(AppStrings.editReminderButtonKey),
                prefixIcon: const Icon(
                  LucideIcons.pencil600,
                  size: AppDimensions.reminderActionIconSize,
                ),
                onPressed: onEdit,
                child: const Text(AppStrings.editAction),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
