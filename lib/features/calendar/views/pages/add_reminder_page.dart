import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/features/calendar/bloc/add_reminder_bloc.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/utils/reminder_picker_utils.dart';
import 'package:keysi_notes/features/calendar/views/layouts/add_reminder_layout.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class AddReminderPage extends StatelessWidget {
  final DateTime initialDate;

  const AddReminderPage({super.key, required this.initialDate});

  @override
  Widget build(BuildContext context) {
    return BlocLayout<AddReminderBloc, AddReminderState>(
      create: (_) => AddReminderBloc(initialDate: initialDate),
      listenWhen: (AddReminderState prev, AddReminderState curr) =>
          prev.submittedReminder == null && curr.submittedReminder != null,
      listener: (BuildContext context, AddReminderState state) {
        NavigationUtils.pop<CalendarReminder>(context, state.submittedReminder);
      },
      builder: (BuildContext context, AddReminderState state) {
        final AddReminderBloc bloc = context.read<AddReminderBloc>();

        return AddReminderLayout(
          state: state,
          onCancel: () => NavigationUtils.pop<CalendarReminder>(context),
          onSubmit: () => bloc.add(const ReminderSubmitted()),
          onTitleChanged: (String title) =>
              bloc.add(ReminderTitleChanged(title)),
          onAllDayChanged: (bool value) =>
              bloc.add(ReminderAllDayToggled(value)),
          onPickAllDayDate: () =>
              ReminderPickerUtils.pickAllDayDate(context, state.startDateTime),
          onPickFromDateTime: () => ReminderPickerUtils.pickFromDateTime(
            context,
            state.startDateTime,
          ),
          onPickToDateTime: () =>
              ReminderPickerUtils.pickToDateTime(context, state.endDateTime),
          onPickRepeat: () =>
              ReminderPickerUtils.pickRepeat(context, state.repeat),
          onPickAlert: () =>
              ReminderPickerUtils.pickAlert(context, state.alert),
          onReminderEnabledChanged: (bool value) =>
              bloc.add(ReminderNotificationToggled(value)),
        );
      },
    );
  }
}
