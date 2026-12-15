import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/bloc/add_reminder_bloc.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_options_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_schedule_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_title_field.dart';
import 'package:keysi_notes/features/shared/views/components/dialog_action_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderEditForm extends StatelessWidget {
  final AddReminderState state;
  final VoidCallback? onClose;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<bool> onAllDayChanged;
  final VoidCallback onPickAllDayDate;
  final VoidCallback onPickFromDateTime;
  final VoidCallback onPickToDateTime;
  final VoidCallback onPickRepeat;
  final VoidCallback onPickAlert;
  final ValueChanged<bool> onReminderEnabledChanged;

  const ReminderEditForm({
    super.key,
    required this.state,
    this.onClose,
    required this.onCancel,
    required this.onSubmit,
    required this.onTitleChanged,
    required this.onAllDayChanged,
    required this.onPickAllDayDate,
    required this.onPickFromDateTime,
    required this.onPickToDateTime,
    required this.onPickRepeat,
    required this.onPickAlert,
    required this.onReminderEnabledChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color cardSurface = context.colors.surface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KeysiModalHeader(
          icon: LucideIcons.pencil600,
          title: AppStrings.editEventTitle,
          onClose: onClose,
        ),
        ReminderTitleField(
          initialValue: state.title,
          autofocus: false,
          errorText: state.titleError,
          backgroundColor: cardSurface,
          onChanged: onTitleChanged,
          onSubmitted: onSubmit,
        ),
        const SizedBox(height: AppStyle.s4),
        ReminderScheduleCard(
          isAllDay: state.isAllDay,
          startDateTime: state.startDateTime,
          endDateTime: state.endDateTime,
          dateTimeError: state.dateTimeError,
          backgroundColor: cardSurface,
          onAllDayChanged: onAllDayChanged,
          onPickAllDayDate: onPickAllDayDate,
          onPickFromDateTime: onPickFromDateTime,
          onPickToDateTime: onPickToDateTime,
        ),
        const SizedBox(height: AppStyle.s4),
        ReminderOptionsCard(
          repeat: state.repeat,
          alert: state.alert,
          isReminderEnabled: state.isReminderEnabled,
          backgroundColor: cardSurface,
          onPickRepeat: onPickRepeat,
          onPickAlert: onPickAlert,
          onReminderEnabledChanged: onReminderEnabledChanged,
        ),
        const SizedBox(height: AppStyle.s5),
        DialogActionRow(
          cancelLabel: AppStrings.cancelAction,
          confirmLabel: AppStrings.saveAction,
          confirmButtonKey: const Key(AppStrings.saveEditedReminderButtonKey),
          onCancel: onCancel,
          onConfirm: onSubmit,
        ),
      ],
    );
  }
}
