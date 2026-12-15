import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_nav_button.dart';
import 'package:keysi_notes/features/calendar/views/components/calendar_today_button.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CalendarCardHeader extends StatelessWidget {
  final bool isYearView;
  final int displayedYear;
  final DateTime focusedMonth;
  final VoidCallback onToggleViewMode;
  final VoidCallback onPrevious;
  final VoidCallback onToday;
  final VoidCallback onNext;

  const CalendarCardHeader({
    super.key,
    required this.isYearView,
    required this.displayedYear,
    required this.focusedMonth,
    required this.onToggleViewMode,
    required this.onPrevious,
    required this.onToday,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String title = isYearView
        ? '$displayedYear'
        : GDateFormat.monthYear(focusedMonth);
    final String toggleTooltip = isYearView
        ? AppStrings.switchToMonthViewTooltip
        : AppStrings.switchToYearViewTooltip;
    final IconData chevron = isYearView
        ? LucideIcons.chevronUp600
        : LucideIcons.chevronDown600;

    return Row(
      spacing: AppStyle.s2,
      children: <Widget>[
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: KeysiButton(
                variant: KButtonVariant.ghost,
                size: KButtonSize.small,
                tooltip: toggleTooltip,
                padding: const EdgeInsets.all(AppStyle.s2),
                suffixIcon: Icon(
                  chevron,
                  size: AppStyle.iconSizeSM,
                  color: colors.primary,
                ),
                onPressed: onToggleViewMode,
                child: Text(
                  title,
                  style: context.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        CalendarNavButton(
          tooltip: isYearView
              ? AppStrings.previousYearTooltip
              : AppStrings.previousMonthTooltip,
          icon: LucideIcons.chevronLeft600,
          onTap: onPrevious,
        ),
        CalendarTodayButton(onTap: onToday),
        CalendarNavButton(
          tooltip: isYearView
              ? AppStrings.nextYearTooltip
              : AppStrings.nextMonthTooltip,
          icon: LucideIcons.chevronRight600,
          onTap: onNext,
        ),
      ],
    );
  }
}
