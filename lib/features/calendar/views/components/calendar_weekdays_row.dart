import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

class CalendarWeekdaysRow extends StatelessWidget {
  const CalendarWeekdaysRow({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Row(
      spacing: AppDimensions.calendarDayCellSpacing,
      children: List<Widget>.generate(AppDimensions.calendarDaysPerWeek, (
        int index,
      ) {
        return Expanded(
          child: Tooltip(
            message: CalendarDateUtils.sundayFirstWeekdayTooltips[index],
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppStyle.s1),
                child: Text(
                  CalendarDateUtils.sundayFirstWeekdays[index],
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.secondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
