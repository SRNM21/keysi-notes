import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/utils/calendar_date_utils.dart';

class MiniMonthGrid extends StatelessWidget {
  final int year;
  final int month;
  final DateTime? today;
  final bool isCurrentMonth;
  final bool isFocusedMonth;
  final bool Function(DateTime date)? hasReminders;
  final void Function(int year, int month) onSelectMonth;

  const MiniMonthGrid({
    super.key,
    required this.year,
    required this.month,
    this.today,
    required this.isCurrentMonth,
    this.isFocusedMonth = false,
    this.hasReminders,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String monthName = CalendarDateUtils.monthNames[month - 1];
    final DateTime firstDayOfMonth = DateTime(year, month);
    final int daysInMonth = CalendarDateUtils.getDaysInMonth(year, month);
    final int leadingOffset = CalendarDateUtils.getSundayFirstOffset(
      firstDayOfMonth,
    );
    final DateTime now = today ?? DateTime.now();

    final Color backgroundColor;
    final Color borderColor;
    final double borderWidth;

    if (isCurrentMonth) {
      backgroundColor = colors.surface;
      borderColor = colors.secondary;
      borderWidth = AppDimensions.borderWidthSubtle;
    } else if (isFocusedMonth) {
      backgroundColor = colors.surface.withValues(
        alpha: AppDimensions.alphaOutlineMuted,
      );
      borderColor = colors.outline;
      borderWidth = AppDimensions.borderWidthThin;
    } else {
      backgroundColor = colors.surface.withValues(
        alpha: AppDimensions.alphaYearDivider,
      );
      borderColor = colors.outline.withValues(
        alpha: AppDimensions.alphaDividerLight,
      );
      borderWidth = AppDimensions.borderWidthThin;
    }

    final BorderRadius radius = AppStyle.borderRadiusLG;

    return RepaintBoundary(
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: radius,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: InkWell(
            onTap: () => onSelectMonth(year, month),
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(AppStyle.s3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _MiniMonthHeader(
                    monthName: monthName,
                    isCurrentMonth: isCurrentMonth,
                    isFocusedMonth: isFocusedMonth,
                  ),
                  const SizedBox(height: AppStyle.s2),
                  const _MiniMonthWeekdaysRow(),
                  const SizedBox(height: AppStyle.s1),
                  ...List<Widget>.generate(AppDimensions.calendarGridRows, (
                    int rowIndex,
                  ) {
                    return SizedBox(
                      height: AppDimensions.miniMonthDayRowHeight,
                      child: Row(
                        children: List<Widget>.generate(
                          AppDimensions.calendarDaysPerWeek,
                          (int colIndex) {
                            final int cellIndex =
                                (rowIndex * AppDimensions.calendarDaysPerWeek) +
                                colIndex;
                            final int dayNumber = cellIndex - leadingOffset + 1;

                            if (dayNumber < 1 || dayNumber > daysInMonth) {
                              return const Expanded(child: SizedBox.shrink());
                            }

                            final DateTime cellDate = DateTime(
                              year,
                              month,
                              dayNumber,
                            );
                            final bool isToday =
                                year == now.year &&
                                month == now.month &&
                                dayNumber == now.day;

                            return Expanded(
                              child: _MiniMonthDayCell(
                                dayNumber: dayNumber,
                                isToday: isToday,
                                hasReminders:
                                    hasReminders?.call(cellDate) ?? false,
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMonthHeader extends StatelessWidget {
  final String monthName;
  final bool isCurrentMonth;
  final bool isFocusedMonth;

  const _MiniMonthHeader({
    required this.monthName,
    required this.isCurrentMonth,
    required this.isFocusedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color titleColor = isCurrentMonth
        ? colors.primary
        : isFocusedMonth
        ? colors.secondary
        : colors.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppStyle.s1),
      child: Row(
        children: <Widget>[
          Text(
            monthName,
            style: context.textTheme.labelLarge?.copyWith(
              color: titleColor,
              height: AppDimensions.lineHeightTight,
            ),
          ),
          if (isCurrentMonth) ...<Widget>[
            const SizedBox(width: AppStyle.s2),
            Container(
              width: AppDimensions.miniMonthDotSize,
              height: AppDimensions.miniMonthDotSize,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniMonthWeekdaysRow extends StatelessWidget {
  const _MiniMonthWeekdaysRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(AppDimensions.calendarDaysPerWeek, (
        int index,
      ) {
        return Expanded(
          child: Center(
            child: Text(
              CalendarDateUtils.sundayFirstWeekdays[index],
              style: context.textTheme.labelSmall?.copyWith(
                fontSize: AppDimensions.miniMonthWeekdayFontSize,
                height: AppDimensions.lineHeightTight,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _MiniMonthDayCell extends StatelessWidget {
  final int dayNumber;
  final bool isToday;
  final bool hasReminders;

  const _MiniMonthDayCell({
    required this.dayNumber,
    required this.isToday,
    this.hasReminders = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              decoration: isToday
                  ? BoxDecoration(
                      color: colors.secondary,
                      shape: BoxShape.circle,
                    )
                  : null,
              child: Text(
                '$dayNumber',
                maxLines: 1,
                softWrap: false,
                style: context.textTheme.labelSmall?.copyWith(
                  fontSize: AppDimensions.miniMonthDayFontSize,
                  height: 1,
                  color: isToday ? colors.onSecondary : colors.onSurface,
                ),
              ),
            ),
            if (hasReminders)
              Positioned(
                bottom: AppDimensions.miniMonthEventDotBottom,
                child: Container(
                  width: AppDimensions.miniMonthEventDotSize,
                  height: AppDimensions.miniMonthEventDotSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday ? colors.onSecondary : colors.secondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
