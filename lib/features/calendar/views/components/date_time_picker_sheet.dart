import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/calendar/bloc/date_time_picker_cubit.dart';
import 'package:keysi_notes/features/calendar/views/components/full_width_time_picker.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/dialog_action_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DateTimePickerSheet extends StatelessWidget {
  final String title;
  final DateTime initialDateTime;
  final bool includeTime;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DateTimePickerSheet({
    super.key,
    required this.title,
    required this.initialDateTime,
    this.includeTime = true,
    this.firstDate,
    this.lastDate,
  });

  static Future<DateTime?> show({
    required BuildContext context,
    required String title,
    required DateTime initialDateTime,
    bool includeTime = true,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    return KeysiSheet.show<DateTime>(
      context: context,
      builder: (BuildContext sheetContext) {
        return DateTimePickerSheet(
          title: title,
          initialDateTime: initialDateTime,
          includeTime: includeTime,
          firstDate: firstDate,
          lastDate: lastDate,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime resolvedFirstDate =
        firstDate ?? DateTime(AppDimensions.calendarYearBase);
    final DateTime resolvedLastDate =
        lastDate ??
        DateTime(
          AppDimensions.calendarLastYear,
          AppDimensions.calendarLastMonth,
          AppDimensions.calendarLastDay,
        );

    final ThemeData calendarTheme = context.theme.copyWith(
      colorScheme: colors.copyWith(
        primary: colors.secondary,
        onPrimary: colors.onSecondary,
        surface: colors.surfaceContainerLow,
        onSurface: colors.onSurface,
      ),
    );

    return BlocLayout<DateTimePickerCubit, DateTime>(
      create: (_) => DateTimePickerCubit(initialDateTime),
      builder: (BuildContext context, DateTime selectedDateTime) {
        final DateTimePickerCubit cubit = context.read<DateTimePickerCubit>();
        final String preview = includeTime
            ? GDateFormat.fullDateTime(selectedDateTime)
            : GDateFormat.fullDate(selectedDateTime);

        return KeysiSheet(
          avoidKeyboard: false,
          maxHeightFraction: AppDimensions.sheetMaxHeightFraction,
          header: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              KeysiModalHeader(
                icon: includeTime
                    ? LucideIcons.calendarClock600
                    : LucideIcons.calendar600,
                title: title,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: AppStyle.s3),
              _DateTimePreviewBanner(preview: preview),
              const SizedBox(height: AppStyle.s2),
            ],
          ),
          footer: Padding(
            padding: const EdgeInsets.only(top: AppStyle.s4),
            child: DialogActionRow(
              cancelLabel: AppStrings.cancelAction,
              confirmLabel: AppStrings.doneAction,
              confirmButtonKey: const Key(
                AppStrings.dateTimePickerDoneButtonKey,
              ),
              onCancel: () => NavigationUtils.pop(context),
              onConfirm: () => NavigationUtils.pop(context, selectedDateTime),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Theme(
                data: calendarTheme,
                child: CalendarDatePicker(
                  initialDate: selectedDateTime,
                  firstDate: resolvedFirstDate,
                  lastDate: resolvedLastDate,
                  onDateChanged: cubit.selectDate,
                ),
              ),
              if (includeTime) ...<Widget>[
                const KeysiDivider(alpha: AppDimensions.alphaOutlineSoft),
                const SizedBox(height: AppStyle.s3),
                FullWidthTimePicker(
                  key: const Key(AppStrings.dateTimePickerTimeWheelKey),
                  initialDateTime: selectedDateTime,
                  onTimeChanged: cubit.selectTime,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DateTimePreviewBanner extends StatelessWidget {
  final String preview;

  const _DateTimePreviewBanner({required this.preview});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiCard(
      variant: KeysiCardVariant.subtle,
      borderRadius: AppStyle.borderRadiusLG,
      borderColor: colors.outline.withValues(
        alpha: AppDimensions.alphaOutlineDialog,
      ),
      borderWidth: AppDimensions.borderWidthThin,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s3,
        vertical: AppDimensions.spacingCompact,
      ),
      child: Text(
        preview,
        key: const Key(AppStrings.dateTimePickerPreviewKey),
        textAlign: TextAlign.center,
        style: context.textTheme.labelLarge?.copyWith(color: colors.primary),
      ),
    );
  }
}
