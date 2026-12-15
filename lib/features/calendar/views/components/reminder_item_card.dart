import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_schedule_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_meta_item.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderItemCard extends StatelessWidget {
  final CalendarReminder reminder;
  final DateTime selectedDate;
  final VoidCallback onTap;
  final DateTime? referenceTime;

  const ReminderItemCard({
    super.key,
    required this.reminder,
    required this.selectedDate,
    required this.onTap,
    this.referenceTime,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String scheduleLabel = ReminderScheduleUtils.formatSchedule(reminder);
    final CalendarReminderStatus status = reminder.statusAt(
      occurrenceDate: selectedDate,
      now: referenceTime,
    );
    final bool isCompleted = status == CalendarReminderStatus.completed;

    return KeysiCard(
      variant: status == CalendarReminderStatus.ongoing
          ? KeysiCardVariant.highlighted
          : KeysiCardVariant.standard,
      margin: const EdgeInsets.only(bottom: AppStyle.s3),
      padding: const EdgeInsets.all(AppStyle.s4),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          _ReminderStatusIconBox(status: status, isAllDay: reminder.isAllDay),
          const SizedBox(width: AppStyle.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  reminder.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontSize: AppDimensions.reminderTitleFontSize,
                    color: isCompleted
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppStyle.s2),
                Wrap(
                  spacing: AppStyle.s2,
                  runSpacing: AppStyle.s1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    ReminderMetaItem(
                      icon: reminder.isAllDay
                          ? LucideIcons.sun600
                          : LucideIcons.clock600,
                      label: scheduleLabel,
                      color: isCompleted
                          ? colors.onSurfaceVariant
                          : colors.secondary,
                    ),
                    _ReminderStatusBadge(status: status),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppStyle.s2),
          ExcludeSemantics(
            child: Icon(
              LucideIcons.chevronRight600,
              size: AppDimensions.reminderActionIconSize,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderStatusIconBox extends StatelessWidget {
  final CalendarReminderStatus status;
  final bool isAllDay;

  const _ReminderStatusIconBox({required this.status, required this.isAllDay});

  @override
  Widget build(BuildContext context) {
    final KeysiIconBoxVariant variant = switch (status) {
      CalendarReminderStatus.completed => KeysiIconBoxVariant.muted,
      CalendarReminderStatus.ongoing => KeysiIconBoxVariant.secondary,
      CalendarReminderStatus.upcoming => KeysiIconBoxVariant.bordered,
    };

    final IconData icon = switch (status) {
      CalendarReminderStatus.completed => LucideIcons.circleCheck600,
      CalendarReminderStatus.ongoing => LucideIcons.clock600,
      CalendarReminderStatus.upcoming =>
        isAllDay ? LucideIcons.sun600 : LucideIcons.calendarClock600,
    };

    return KeysiIconBox(
      icon: icon,
      variant: variant,
      size: AppDimensions.reminderStatusIconBoxSize,
      iconSize: AppDimensions.reminderActionIconSize,
    );
  }
}

class _ReminderStatusBadge extends StatelessWidget {
  final CalendarReminderStatus status;

  const _ReminderStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final KeysiBadgeVariant variant = switch (status) {
      CalendarReminderStatus.completed => KeysiBadgeVariant.muted,
      CalendarReminderStatus.ongoing => KeysiBadgeVariant.secondary,
      CalendarReminderStatus.upcoming => KeysiBadgeVariant.bordered,
    };

    return KeysiBadge(
      label: status.label,
      variant: variant,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingCompact,
        vertical: AppStyle.s1,
      ),
    );
  }
}
