import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';

class CalendarEventDots extends StatelessWidget {
  final int count;
  final bool isToday;

  const CalendarEventDots({
    super.key,
    required this.count,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final int visibleDots = math.min(count, AppDimensions.calendarMaxEventDots);
    if (visibleDots <= 0) {
      return const SizedBox.shrink();
    }

    final ColorScheme colors = context.colors;
    final Color dotColor = isToday ? colors.onSecondary : colors.secondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimensions.calendarReminderDotSpacing,
      children: List<Widget>.generate(visibleDots, (int _) {
        return Container(
          width: AppDimensions.calendarReminderDotSize,
          height: AppDimensions.calendarReminderDotSize,
          decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
        );
      }),
    );
  }
}
