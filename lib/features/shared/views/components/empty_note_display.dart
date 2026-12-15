import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/status_icon_circle.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EmptyNoteDisplay extends StatelessWidget {
  final String? title;
  final String? message;
  final IconData? icon;

  const EmptyNoteDisplay({super.key, this.title, this.message, this.icon});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Center(
      child: KeysiCard(
        variant: KeysiCardVariant.muted,
        borderRadius: AppStyle.borderRadiusXXXL,
        margin: const EdgeInsets.symmetric(horizontal: AppStyle.s6),
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.emptyStateMaxWidth,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s6,
          vertical: AppStyle.s8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            StatusIconCircle(
              size: AppDimensions.emptyIconSize,
              icon: icon ?? LucideIcons.notebookPen600,
              iconSize: AppStyle.iconSizeLG,
              backgroundColor: colors.surface,
              iconColor: colors.secondary,
              border: Border.all(
                color: colors.outline.withValues(
                  alpha: AppDimensions.alphaOutlineDialog,
                ),
                width: AppDimensions.borderWidthDefault,
              ),
            ),
            const SizedBox(height: AppStyle.s4),
            Text(
              title ?? AppStrings.emptyNotesTitle,
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: AppStyle.s2),
            Text(
              message ?? AppStrings.emptyNotesMessage,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
