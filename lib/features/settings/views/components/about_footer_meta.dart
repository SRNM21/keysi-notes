import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AboutFooterMeta extends StatelessWidget {
  final String versionLabel;
  final VoidCallback onOpenPortfolio;

  const AboutFooterMeta({
    super.key,
    required this.versionLabel,
    required this.onOpenPortfolio,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: AppStyle.s3),
      child: Column(
        spacing: AppStyle.s1,
        children: <Widget>[
          KeysiButton(
            key: const ValueKey<String>(AppStrings.aboutPortfolioButtonKey),
            variant: KButtonVariant.ghost,
            size: KButtonSize.small,
            onPressed: onOpenPortfolio,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppStyle.s2,
              children: <Widget>[
                Flexible(
                  child: Text(
                    AppStrings.aboutPortfolioUrl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: colors.primary,
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    LucideIcons.externalLink600,
                    size: AppDimensions.buttonIconSizeXS,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (versionLabel.isNotEmpty)
            Text(
              versionLabel,
              key: const ValueKey<String>(AppStrings.aboutVersionTextKey),
              textAlign: TextAlign.center,
              style: textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
