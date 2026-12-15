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

  static Future<void> pickAllDayDate(
    BuildContext context,
    DateTime currentStart,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final AddReminderBloc bloc = context.read<AddReminderBloc>();
    final DateTime? picked = await DateTimePickerSheet.show(
      context: context,
      title: AppStrings.selectDateTitle,
      initialDateTime: currentStart,
      includeTime: false,
    );

    if (picked != null && !bloc.isClosed) {
      bloc.add(ReminderAllDayDateChanged(picked));
    }
  }

  static Future<void> pickFromDateTime(
    BuildContext context,
    DateTime currentStart,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final AddReminderBloc bloc = context.read<AddReminderBloc>();
    final DateTime? picked = await DateTimePickerSheet.show(
      context: context,
      title: AppStrings.fromLabel,
      initialDateTime: currentStart,
    );

    if (picked != null && !bloc.isClosed) {
      bloc.add(ReminderStartDateTimeChanged(picked));
    }
  }

  static Future<void> pickToDateTime(
    BuildContext context,
    DateTime currentEnd,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final AddReminderBloc bloc = context.read<AddReminderBloc>();
    final DateTime? picked = await DateTimePickerSheet.show(
      context: context,
      title: AppStrings.toLabel,
      initialDateTime: currentEnd,
    );

    if (picked != null && !bloc.isClosed) {
      bloc.add(ReminderEndDateTimeChanged(picked));
    }
  }

  static Future<void> pickRepeat(
    BuildContext context,
    ReminderRepeat currentRepeat,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final AddReminderBloc bloc = context.read<AddReminderBloc>();
    final ReminderRepeat? picked = await RepeatPickerSheet.show(
      context: context,
      selectedRepeat: currentRepeat,
    );

    if (picked != null && !bloc.isClosed) {
      bloc.add(ReminderRepeatChanged(picked));
    }
  }

  static Future<void> pickAlert(
    BuildContext context,
    ReminderAlert currentAlert,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final AddReminderBloc bloc = context.read<AddReminderBloc>();
    final ReminderAlert? picked = await ReminderAlertPickerSheet.show(
      context: context,
      selectedAlert: currentAlert,
    );

    if (picked != null && !bloc.isClosed) {
      bloc.add(ReminderAlertChanged(picked));
    }
  }
}
