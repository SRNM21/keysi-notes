import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/bloc/add_reminder_bloc.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/calendar/views/components/date_time_picker_sheet.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_alert_picker_sheet.dart';
import 'package:keysi_notes/features/calendar/views/components/repeat_picker_sheet.dart';

class ReminderPickerUtils {
  const ReminderPickerUtils._();

  static Future<void> _pickAndDispatch<T>(
    BuildContext context, {
    required Future<T?> Function() pick,
    required AddReminderEvent Function(T value) buildEvent,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final AddReminderBloc bloc = context.read<AddReminderBloc>();
    final T? picked = await pick();

    if (picked != null && !bloc.isClosed) {
      bloc.add(buildEvent(picked));
    }
  }

  static Future<void> pickAllDayDate(
    BuildContext context,
    DateTime currentStart,
  ) => _pickAndDispatch<DateTime>(
    context,
    pick: () => DateTimePickerSheet.show(
      context: context,
      title: AppStrings.selectDateTitle,
      initialDateTime: currentStart,
      includeTime: false,
    ),
    buildEvent: ReminderAllDayDateChanged.new,
  );

  static Future<void> pickFromDateTime(
    BuildContext context,
    DateTime currentStart,
  ) => _pickAndDispatch<DateTime>(
    context,
    pick: () => DateTimePickerSheet.show(
      context: context,
      title: AppStrings.fromLabel,
      initialDateTime: currentStart,
    ),
    buildEvent: ReminderStartDateTimeChanged.new,
  );

  static Future<void> pickToDateTime(
    BuildContext context,
    DateTime currentEnd,
  ) => _pickAndDispatch<DateTime>(
    context,
    pick: () => DateTimePickerSheet.show(
      context: context,
      title: AppStrings.toLabel,
      initialDateTime: currentEnd,
    ),
    buildEvent: ReminderEndDateTimeChanged.new,
  );

  static Future<void> pickRepeat(
    BuildContext context,
    ReminderRepeat currentRepeat,
  ) => _pickAndDispatch<ReminderRepeat>(
    context,
    pick: () =>
        RepeatPickerSheet.show(context: context, selectedRepeat: currentRepeat),
    buildEvent: ReminderRepeatChanged.new,
  );

  static Future<void> pickAlert(
    BuildContext context,
    ReminderAlert currentAlert,
  ) => _pickAndDispatch<ReminderAlert>(
    context,
    pick: () => ReminderAlertPickerSheet.show(
      context: context,
      selectedAlert: currentAlert,
    ),
    buildEvent: ReminderAlertChanged.new,
  );
}
