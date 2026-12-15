import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ErrorBanner extends StatelessWidget {
  final String message;

  const ErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Semantics(
      liveRegion: true,
      child: KeysiCard(
        variant: KeysiCardVariant.destructive,
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s4,
          vertical: AppDimensions.spacingCompact,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppStyle.s2,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                LucideIcons.circleAlert600,
                size: AppStyle.iconSizeXS,
                color: colors.onErrorContainer,
              ),
            ),
            Flexible(
              child: Text(
                message,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onErrorContainer,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
