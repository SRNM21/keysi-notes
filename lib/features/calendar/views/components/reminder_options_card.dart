import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_form_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_notification_row.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_selector_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderOptionsCard extends StatelessWidget {
  final ReminderRepeat repeat;
  final ReminderAlert alert;
  final bool isReminderEnabled;
  final Color? backgroundColor;
  final VoidCallback onPickRepeat;
  final VoidCallback onPickAlert;
  final ValueChanged<bool> onReminderEnabledChanged;

  const ReminderOptionsCard({
    super.key,
    required this.repeat,
    required this.alert,
    required this.isReminderEnabled,
    this.backgroundColor,
    required this.onPickRepeat,
    required this.onPickAlert,
    required this.onReminderEnabledChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ReminderFormCard(
      backgroundColor: backgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ReminderSelectorRow(
            rowKey: const Key(AppStrings.repeatButtonKey),
            icon: LucideIcons.repeat600,
            label: AppStrings.repeatLabel,
            value: repeat.label,
            onTap: onPickRepeat,
          ),
          const KeysiDivider(),
          ReminderNotificationRow(
            isEnabled: isReminderEnabled,
            onChanged: onReminderEnabledChanged,
          ),
          if (isReminderEnabled) ...<Widget>[
            const KeysiDivider(),
            ReminderSelectorRow(
              rowKey: const Key(AppStrings.reminderAlertButtonKey),
              icon: LucideIcons.bell600,
              label: AppStrings.reminderLabel,
              value: alert.displayLabel,
              onTap: onPickAlert,
            ),
          ],
        ],
      ),
    );
  }
}
