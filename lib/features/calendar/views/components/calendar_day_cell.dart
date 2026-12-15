import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_event_dots.dart';

class CalendarDayCell extends StatelessWidget {
  final double cellSize;
  final int dayNumber;
  final bool isSelected;
  final bool isToday;
  final int reminderCount;
  final VoidCallback onTap;

  const CalendarDayCell({
    super.key,
    required this.cellSize,
    required this.dayNumber,
    required this.isSelected,
    required this.isToday,
    required this.reminderCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color backgroundColor;
    final Border? border;
    final Color textColor;

    if (isToday) {
      backgroundColor = colors.secondary;
      border = null;
      textColor = colors.onSecondary;
    } else if (isSelected) {
      backgroundColor = colors.surface;
      border = Border.all(
        color: colors.secondary,
        width: AppDimensions.borderWidthFocused,
      );
      textColor = colors.secondary;
    } else {
      backgroundColor = Colors.transparent;
      border = null;
      textColor = colors.onSurface;
    }

    final BorderRadius radius = AppStyle.borderRadiusLG;
    final double dayFontSize =
        cellSize < AppDimensions.calendarCompactCellBreakpoint
        ? AppDimensions.calendarCompactDayFontSize
        : AppDimensions.calendarRegularDayFontSize;

    return SizedBox(
      width: cellSize,
      height: cellSize,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: radius,
            border: border,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Text(
                  '$dayNumber',
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontSize: dayFontSize,
                    color: textColor,
                    height: 1,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                if (reminderCount > 0)
                  Positioned(
                    bottom:
                        cellSize < AppDimensions.calendarCompactDotBreakpoint
                        ? AppDimensions.calendarCompactDotBottom
                        : AppDimensions.calendarRegularDotBottom,
                    child: CalendarEventDots(
                      count: reminderCount,
                      isToday: isToday,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
