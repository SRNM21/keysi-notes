import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/types/keysi_card_types.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

export 'package:keysi_notes/features/shared/types/keysi_card_types.dart';

class KeysiCard extends StatelessWidget {
  final Widget child;
  final KeysiCardVariant variant;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxConstraints? constraints;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final Key? tileKey;
  final String? semanticsLabel;
  final bool? semanticSelected;

  const KeysiCard({
    super.key,
    required this.child,
    this.variant = KeysiCardVariant.standard,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.constraints,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.tileKey,
    this.semanticsLabel,
    this.semanticSelected,
  });

  BorderRadius get _resolvedRadius {
    if (borderRadius != null) {
      return borderRadius!;
    }
    return switch (variant) {
      KeysiCardVariant.standard ||
      KeysiCardVariant.subtle ||
      KeysiCardVariant.muted ||
      KeysiCardVariant.highlighted => AppStyle.borderRadiusXXL,
      KeysiCardVariant.elevated => AppStyle.borderRadiusXXXL,
      KeysiCardVariant.destructive => AppStyle.borderRadiusXL,
      KeysiCardVariant.pill => AppStyle.borderRadiusPill,
    };
  }

  Color _resolvedBackground(ColorScheme colors) {
    if (backgroundColor != null) {
      return backgroundColor!;
    }
    return switch (variant) {
      KeysiCardVariant.standard ||
      KeysiCardVariant.elevated ||
      KeysiCardVariant.highlighted ||
      KeysiCardVariant.pill => colors.surfaceContainerLow,
      KeysiCardVariant.subtle => colors.surface,
      KeysiCardVariant.muted => colors.surfaceContainerLow.withValues(
        alpha: AppDimensions.alphaEmptySurface,
      ),
      KeysiCardVariant.destructive => colors.errorContainer,
    };
  }

  Color _resolvedBorderColor(ColorScheme colors) {
    if (borderColor != null) {
      return borderColor!;
    }
    return switch (variant) {
      KeysiCardVariant.standard ||
      KeysiCardVariant.elevated ||
      KeysiCardVariant.subtle => colors.outline.withValues(
        alpha: AppDimensions.alphaOutlineCard,
      ),
      KeysiCardVariant.muted => colors.outline.withValues(
        alpha: AppDimensions.alphaOutlineMuted,
      ),
      KeysiCardVariant.highlighted => colors.secondary,
      KeysiCardVariant.destructive => colors.error.withValues(
        alpha: AppDimensions.alphaErrorBorder,
      ),
      KeysiCardVariant.pill => colors.outline.withValues(
        alpha: AppDimensions.alphaOutlineStrong,
      ),
    };
  }

  double get _resolvedBorderWidth {
    if (borderWidth != null) {
      return borderWidth!;
    }
    return switch (variant) {
      KeysiCardVariant.standard ||
      KeysiCardVariant.subtle ||
      KeysiCardVariant.muted ||
      KeysiCardVariant.pill => AppDimensions.borderWidthDefault,
      KeysiCardVariant.elevated ||
      KeysiCardVariant.highlighted => AppDimensions.borderWidthCard,
      KeysiCardVariant.destructive => AppDimensions.borderWidthThin,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final BorderRadius radius = _resolvedRadius;
    final bool isInteractive = onTap != null || onLongPress != null;

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (isInteractive) {
      content = InkWell(
        key: tileKey,
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: radius,
        child: content,
      );
    }

    Widget card = Material(
      color: _resolvedBackground(colors),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: _resolvedBorderColor(colors),
          width: _resolvedBorderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );

    if (width != null || height != null) {
      card = SizedBox(width: width, height: height, child: card);
    }

    if (constraints != null) {
      card = ConstrainedBox(constraints: constraints!, child: card);
    }

    if (semanticsLabel != null || semanticSelected != null) {
      card = Semantics(
        button: isInteractive ? true : null,
        selected: semanticSelected,
        label: semanticsLabel,
        child: card,
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}

class KeysiSelectableCard extends StatelessWidget {
  final Key? tileKey;
  final Widget child;
  final bool isSelected;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final double minHeight;
  final bool showCheckmark;
  final String? semanticsLabel;

  const KeysiSelectableCard({
    super.key,
    this.tileKey,
    required this.child,
    required this.isSelected,
    required this.onTap,
    this.padding,
    this.margin,
    this.borderRadius,
    this.minHeight = AppDimensions.selectableTileMinHeight,
    this.showCheckmark = false,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Widget body = showCheckmark
        ? Row(
            spacing: AppStyle.s3,
            children: <Widget>[
              Expanded(child: child),
              if (isSelected)
                ExcludeSemantics(
                  child: Icon(
                    LucideIcons.check600,
                    size: AppDimensions.compactIconSize,
                    color: colors.secondary,
                  ),
                ),
            ],
          )
        : child;

    return KeysiCard(
      tileKey: tileKey,
      variant: isSelected
          ? KeysiCardVariant.highlighted
          : KeysiCardVariant.standard,
      backgroundColor: isSelected ? colors.surface : colors.surfaceContainerLow,
      borderRadius: borderRadius ?? AppStyle.borderRadiusXL,
      borderWidth: isSelected
          ? AppDimensions.borderWidthCard
          : AppDimensions.borderWidthThin,
      margin: margin,
      constraints: BoxConstraints(minHeight: minHeight),
      padding:
          padding ??
          const EdgeInsets.symmetric(
            horizontal: AppStyle.s4,
            vertical: AppStyle.s3,
          ),
      onTap: onTap,
      semanticSelected: isSelected,
      semanticsLabel: semanticsLabel,
      child: Align(alignment: Alignment.centerLeft, child: body),
    );
  }
}

class KeysiDivider extends StatelessWidget {
  final double alpha;

  const KeysiDivider({super.key, this.alpha = AppDimensions.alphaDividerLight});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: AppDimensions.dividerHeight,
      thickness: AppDimensions.dividerThickness,
      color: context.colors.outline.withValues(alpha: alpha),
    );
  }
}
