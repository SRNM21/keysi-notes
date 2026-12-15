import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/bloc/add_reminder_bloc.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_options_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_schedule_card.dart';
import 'package:keysi_notes/features/calendar/views/components/reminder_title_field.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/dialog_action_row.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AddReminderLayout extends StatelessWidget {
  final AddReminderState state;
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

  const AddReminderLayout({
    super.key,
    required this.state,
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
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppPageHeader(
              padding: const EdgeInsets.symmetric(
                horizontal: AppStyle.s5,
                vertical: AppStyle.s3,
              ),
              leading: HeaderIconButton(
                tooltip: AppStrings.backTooltip,
                icon: LucideIcons.arrowLeft600,
                onPressed: onCancel,
              ),
              title: AppStrings.newReminderTitle,
              centerTitle: true,
              trailing: HeaderIconButton(
                tooltip: AppStrings.saveReminderTooltip,
                icon: LucideIcons.check600,
                onPressed: onSubmit,
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.addReminderMaxWidth,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppStyle.s5,
                      AppStyle.s3,
                      AppStyle.s5,
                      AppStyle.s5,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        ReminderTitleField(
                          errorText: state.titleError,
                          onChanged: onTitleChanged,
                          onSubmitted: onSubmit,
                        ),
                        const SizedBox(height: AppStyle.s4),
                        ReminderScheduleCard(
                          isAllDay: state.isAllDay,
                          startDateTime: state.startDateTime,
                          endDateTime: state.endDateTime,
                          dateTimeError: state.dateTimeError,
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
                          onPickRepeat: onPickRepeat,
                          onPickAlert: onPickAlert,
                          onReminderEnabledChanged: onReminderEnabledChanged,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.addReminderMaxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppStyle.s5,
                    AppStyle.s2,
                    AppStyle.s5,
                    AppStyle.s5,
                  ),
                  child: DialogActionRow(
                    cancelLabel: AppStrings.cancelAction,
                    confirmLabel: AppStrings.addReminderAction,
                    confirmButtonKey: const Key(
                      AppStrings.submitReminderButtonKey,
                    ),
                    onCancel: onCancel,
                    onConfirm: onSubmit,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
