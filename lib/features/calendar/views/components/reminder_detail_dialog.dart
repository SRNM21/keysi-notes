import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/keysi_dialog.dart';
import 'package:keysi_notes/features/calendar/bloc/add_reminder_bloc.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/domain/types/reminder_detail_result.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_picker_utils.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_detail_view.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_edit_form.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class ReminderDetailDialog extends StatelessWidget {
  final CalendarReminder reminder;
  final DateTime? occurrenceDate;

  const ReminderDetailDialog({
    super.key,
    required this.reminder,
    this.occurrenceDate,
  });

  static Future<ReminderDetailResult?> show({
    required BuildContext context,
    required CalendarReminder reminder,
    DateTime? occurrenceDate,
  }) {
    return KeysiDialog.showModalDialog<ReminderDetailResult>(
      context: context,
      builder: (BuildContext dialogContext) {
        return ReminderDetailDialog(
          reminder: reminder,
          occurrenceDate: occurrenceDate,
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await KeysiConfirmationDialog.show(
      context: context,
      title: AppStrings.deleteReminderTitle,
      message: AppStrings.deleteReminderMessage(reminder.title),
      confirmVariant: KButtonVariant.destructiveSolid,
      cancelButtonKey: const Key(AppStrings.cancelConfirmationButtonKey),
      confirmButtonKey: const Key(AppStrings.confirmDeleteReminderButtonKey),
    );

    if (confirmed == true && context.mounted) {
      NavigationUtils.pop(context, ReminderDetailDeleted(reminder.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocLayout<AddReminderBloc, AddReminderState>(
      create: (_) => AddReminderBloc(
        initialDate: reminder.date,
        initialReminder: reminder,
        isEditing: false,
      ),
      listenWhen: (AddReminderState prev, AddReminderState curr) =>
          prev.submittedReminder == null && curr.submittedReminder != null,
      listener: (BuildContext context, AddReminderState state) {
        NavigationUtils.pop(
          context,
          ReminderDetailUpdated(state.submittedReminder!),
        );
      },
      builder: (BuildContext context, AddReminderState state) {
        final AddReminderBloc bloc = context.read<AddReminderBloc>();

        return KeysiModalDialog(
          child: state.isEditing
              ? ReminderEditForm(
                  state: state,
                  onClose: () => NavigationUtils.pop(context),
                  onCancel: () =>
                      bloc.add(const ReminderEditModeChanged(false)),
                  onSubmit: () => bloc.add(const ReminderSubmitted()),
                  onTitleChanged: (String title) =>
                      bloc.add(ReminderTitleChanged(title)),
                  onAllDayChanged: (bool value) =>
                      bloc.add(ReminderAllDayToggled(value)),
                  onPickAllDayDate: () => ReminderPickerUtils.pickAllDayDate(
                    context,
                    state.startDateTime,
                  ),
                  onPickFromDateTime: () =>
                      ReminderPickerUtils.pickFromDateTime(
                        context,
                        state.startDateTime,
                      ),
                  onPickToDateTime: () => ReminderPickerUtils.pickToDateTime(
                    context,
                    state.endDateTime,
                  ),
                  onPickRepeat: () =>
                      ReminderPickerUtils.pickRepeat(context, state.repeat),
                  onPickAlert: () =>
                      ReminderPickerUtils.pickAlert(context, state.alert),
                  onReminderEnabledChanged: (bool value) =>
                      bloc.add(ReminderNotificationToggled(value)),
                )
              : ReminderDetailView(
                  reminder: reminder,
                  occurrenceDate: occurrenceDate,
                  onClose: () => NavigationUtils.pop(context),
                  onEdit: () => bloc.add(const ReminderEditModeChanged(true)),
                  onDelete: () => unawaited(_confirmDelete(context)),
                ),
        );
      },
    );
  }
}
