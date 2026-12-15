import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/status_icon_circle.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReminderEmptyCard extends StatelessWidget {
  const ReminderEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiCard(
      variant: KeysiCardVariant.muted,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          StatusIconCircle(
            size: AppDimensions.reminderEmptyIconSize,
            icon: LucideIcons.calendarHeart600,
            iconSize: AppStyle.iconSizeSM,
            backgroundColor: colors.surface,
            iconColor: colors.secondary,
            border: Border.all(
              color: colors.outline.withValues(
                alpha: AppDimensions.alphaOutlineDialog,
              ),
            ),
          ),
          const SizedBox(height: AppStyle.s3),
          Text(
            AppStrings.calendarEmptyRemindersText,
            style: context.textTheme.titleSmall?.copyWith(
              fontSize: AppDimensions.reminderTitleFontSize,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
