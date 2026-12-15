import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/types/keysi_badge_types.dart';

export 'package:keysi_notes/features/shared/types/keysi_badge_types.dart';

class KeysiBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final KeysiBadgeVariant variant;
  final double iconSize;
  final EdgeInsetsGeometry? padding;
  final String? semanticsLabel;

  const KeysiBadge({
    super.key,
    required this.label,
    this.icon,
    this.variant = KeysiBadgeVariant.bordered,
    this.iconSize = AppDimensions.statusChipIconSize,
    this.padding,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    final Color backgroundColor = switch (variant) {
      KeysiBadgeVariant.subtle || KeysiBadgeVariant.bordered => colors.surface,
      KeysiBadgeVariant.primary => colors.primary,
      KeysiBadgeVariant.secondary => colors.secondary,
      KeysiBadgeVariant.muted => colors.surfaceContainer,
      KeysiBadgeVariant.destructive => colors.errorContainer,
    };

    final Color foregroundColor = switch (variant) {
      KeysiBadgeVariant.subtle || KeysiBadgeVariant.bordered => colors.primary,
      KeysiBadgeVariant.primary => colors.onPrimary,
      KeysiBadgeVariant.secondary => colors.onSecondary,
      KeysiBadgeVariant.muted => colors.onSurfaceVariant,
      KeysiBadgeVariant.destructive => colors.onErrorContainer,
    };

    final BoxBorder? border = switch (variant) {
      KeysiBadgeVariant.bordered => Border.all(
        color: colors.outline.withValues(
          alpha: AppDimensions.alphaOutlineMuted,
        ),
      ),
      KeysiBadgeVariant.destructive => Border.all(
        color: colors.error.withValues(alpha: AppDimensions.alphaErrorBorder),
      ),
      KeysiBadgeVariant.subtle ||
      KeysiBadgeVariant.primary ||
      KeysiBadgeVariant.secondary ||
      KeysiBadgeVariant.muted => null,
    };

    final TextStyle? textStyle = context.textTheme.labelSmall?.copyWith(
      color: foregroundColor,
    );

    final Widget child = icon == null
        ? Text(
            label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppStyle.s2,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(icon, size: iconSize, color: foregroundColor),
              ),
              Flexible(
                child: Text(
                  label,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final Widget badge = Container(
      padding:
          padding ??
          const EdgeInsets.symmetric(
            horizontal: AppStyle.s3,
            vertical: AppDimensions.badgeVerticalPadding,
          ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppStyle.borderRadiusPill,
        border: border,
      ),
      child: child,
    );

    if (semanticsLabel != null) {
      return Semantics(
        label: semanticsLabel,
        excludeSemantics: true,
        child: badge,
      );
    }

    return badge;
  }
}

class KeysiIconBox extends StatelessWidget {
  final IconData icon;
  final KeysiIconBoxVariant variant;
  final double? size;
  final double iconSize;
  final EdgeInsetsGeometry? padding;
  final Color? iconColor;
  final bool enabled;
  final bool excludeSemantics;

  const KeysiIconBox({
    super.key,
    required this.icon,
    this.variant = KeysiIconBoxVariant.bordered,
    this.size,
    this.iconSize = AppStyle.iconSizeSM,
    this.padding,
    this.iconColor,
    this.enabled = true,
    this.excludeSemantics = true,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    final Color backgroundColor = switch (variant) {
      KeysiIconBoxVariant.subtle ||
      KeysiIconBoxVariant.bordered => colors.surface,
      KeysiIconBoxVariant.primary => colors.primary,
      KeysiIconBoxVariant.secondary => colors.secondary,
      KeysiIconBoxVariant.muted => colors.surfaceContainer,
      KeysiIconBoxVariant.destructive => colors.errorContainer,
    };

    final Color resolvedIconColor =
        iconColor ??
        switch (variant) {
          KeysiIconBoxVariant.subtle => colors.secondary,
          KeysiIconBoxVariant.bordered => colors.primary,
          KeysiIconBoxVariant.primary => colors.onPrimary,
          KeysiIconBoxVariant.secondary => colors.onSecondary,
          KeysiIconBoxVariant.muted => colors.onSurfaceVariant,
          KeysiIconBoxVariant.destructive => colors.onErrorContainer,
        };

    final Color effectiveIconColor = enabled
        ? resolvedIconColor
        : colors.onSurfaceVariant.withValues(
            alpha: AppDimensions.alphaDisabled,
          );

    final BoxBorder? border = switch (variant) {
      KeysiIconBoxVariant.bordered => Border.all(
        color: colors.outline.withValues(
          alpha: AppDimensions.alphaOutlineMuted,
        ),
      ),
      KeysiIconBoxVariant.destructive => Border.all(
        color: colors.error.withValues(alpha: AppDimensions.alphaErrorBorder),
      ),
      KeysiIconBoxVariant.subtle ||
      KeysiIconBoxVariant.primary ||
      KeysiIconBoxVariant.secondary ||
      KeysiIconBoxVariant.muted => null,
    };

    final Widget box = Container(
      width: padding == null ? (size ?? AppDimensions.iconBoxSize) : null,
      height: padding == null ? (size ?? AppDimensions.iconBoxSize) : null,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppStyle.borderRadiusLG,
        border: border,
      ),
      child: Icon(icon, size: iconSize, color: effectiveIconColor),
    );

    if (excludeSemantics) {
      return ExcludeSemantics(child: box);
    }

    return box;
  }
}
