import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/types/k_button_types.dart';

export 'package:keysi_notes/features/shared/types/k_button_types.dart';

class KeysiButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPressed;

  final KButtonVariant variant;
  final KButtonSize size;
  final bool isPill;
  final bool isExpanded;

  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ButtonStyle? style;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final String? tooltip;
  final String? semanticsLabel;

  const KeysiButton({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPressed,
    this.variant = KButtonVariant.primary,
    this.size = KButtonSize.medium,
    this.isPill = false,
    this.isExpanded = false,
    this.prefixIcon,
    this.suffixIcon,
    this.style,
    this.padding,
    this.constraints,
    this.tooltip,
    this.semanticsLabel,
  });

  double get _iconSize {
    return switch (size) {
      KButtonSize.extraSmall => AppDimensions.buttonIconSizeXS,
      KButtonSize.small => AppStyle.iconSizeSM,
      KButtonSize.medium => AppStyle.iconSizeSM,
      KButtonSize.large => AppStyle.iconSizeMD,
    };
  }

  double get _minimumHeight {
    return switch (size) {
      KButtonSize.extraSmall => AppStyle.s7,
      KButtonSize.small => AppStyle.s9,
      KButtonSize.medium => AppDimensions.buttonMinHeightMedium,
      KButtonSize.large => AppStyle.s10,
    };
  }

  EdgeInsetsGeometry get _defaultPadding {
    return switch (size) {
      KButtonSize.extraSmall => const EdgeInsets.symmetric(
        horizontal: AppStyle.s2,
        vertical: AppStyle.s1,
      ),
      KButtonSize.small => const EdgeInsets.symmetric(
        horizontal: AppStyle.s3,
        vertical: AppStyle.s1,
      ),
      KButtonSize.medium => const EdgeInsets.symmetric(
        horizontal: AppStyle.s4,
        vertical: AppStyle.s2,
      ),
      KButtonSize.large => const EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s2,
      ),
    };
  }

  BorderRadiusGeometry get _borderRadius {
    if (isPill) {
      return AppStyle.borderRadiusPill;
    }

    return switch (size) {
      KButtonSize.extraSmall => AppStyle.borderRadiusLG,
      KButtonSize.small => AppStyle.borderRadiusXL,
      KButtonSize.medium => AppStyle.borderRadiusXXL,
      KButtonSize.large => AppStyle.borderRadiusXXL,
    };
  }

  TextStyle? _textStyle(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return switch (size) {
      KButtonSize.extraSmall => textTheme.labelMedium,
      KButtonSize.small => textTheme.labelLarge,
      KButtonSize.medium => textTheme.titleSmall,
      KButtonSize.large => textTheme.titleMedium,
    };
  }

  Color _disabled(Color color) =>
      color.withValues(alpha: AppDimensions.alphaHalf);

  WidgetStateProperty<Color?> _foregroundProperty(Color color) {
    return WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return _disabled(color);
      }
      return color;
    });
  }

  WidgetStateProperty<BorderSide?> _borderProperty({
    required Color focusColor,
    BorderSide? Function(Set<WidgetState> states)? baseResolver,
  }) {
    return WidgetStateProperty.resolveWith<BorderSide?>((
      Set<WidgetState> states,
    ) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(
          color: focusColor,
          width: AppDimensions.borderWidthFocusRing,
        );
      }
      return baseResolver?.call(states);
    });
  }

  ButtonStyle _buildVariantStyle(BuildContext context) {
    final ColorScheme colors = context.colors;

    return switch (variant) {
      KButtonVariant.primary => _primaryStyle(colors),
      KButtonVariant.secondary => _secondaryStyle(colors),
      KButtonVariant.tonal => _tonalStyle(colors),
      KButtonVariant.outline => _outlineStyle(colors),
      KButtonVariant.ghost => _ghostStyle(colors),
      KButtonVariant.destructive => _destructiveStyle(colors),
      KButtonVariant.destructiveSolid => _destructiveSolidStyle(colors),
      KButtonVariant.destructiveGhost => _destructiveGhostStyle(colors),
    };
  }

  ButtonStyle _primaryStyle(ColorScheme colors) {
    final Color fill = colors.secondary;
    final Color foreground = colors.onSecondary;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return _disabled(fill);
        }
        if (states.contains(WidgetState.pressed)) {
          return fill.withValues(alpha: AppDimensions.alphaPressedFill);
        }
        if (states.contains(WidgetState.hovered)) {
          return fill.withValues(alpha: AppDimensions.alphaHoverFill);
        }
        return fill;
      }),
      foregroundColor: _foregroundProperty(foreground),
      side: _borderProperty(
        focusColor: colors.primary.withValues(alpha: AppDimensions.alphaHalf),
      ),
      overlayColor: _interactionColor(foreground),
    );
  }

  ButtonStyle _secondaryStyle(ColorScheme colors) {
    final bool isDark = colors.brightness == Brightness.dark;
    final Color fill = isDark ? colors.surfaceContainer : colors.surface;
    final Color activeFill = isDark
        ? colors.surfaceContainerHighest
        : colors.surfaceContainer;
    final Color foreground = colors.primary;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return _disabled(fill);
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return activeFill;
        }
        return fill;
      }),
      foregroundColor: _foregroundProperty(foreground),
      side: _borderProperty(
        focusColor: colors.primary.withValues(alpha: AppDimensions.alphaHalf),
        baseResolver: (Set<WidgetState> states) {
          final Color borderColor = states.contains(WidgetState.disabled)
              ? _disabled(colors.outline)
              : colors.outline.withValues(
                  alpha: AppDimensions.alphaOutlineStrong,
                );
          return BorderSide(
            color: borderColor,
            width: AppDimensions.borderWidthMedium,
          );
        },
      ),
      overlayColor: _interactionColor(colors.secondary),
    );
  }

  ButtonStyle _tonalStyle(ColorScheme colors) {
    final bool isDark = colors.brightness == Brightness.dark;
    final Color fill = isDark
        ? colors.surfaceContainerHighest
        : colors.surfaceContainer;
    final Color activeFill = isDark
        ? colors.surfaceContainer
        : colors.surfaceContainerHighest;
    final Color foreground = colors.primary;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return _disabled(fill);
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return activeFill;
        }
        return fill;
      }),
      foregroundColor: _foregroundProperty(foreground),
      side: _borderProperty(
        focusColor: colors.primary.withValues(alpha: AppDimensions.alphaHalf),
        baseResolver: (Set<WidgetState> states) {
          final Color borderColor = states.contains(WidgetState.disabled)
              ? _disabled(colors.outline)
              : colors.outline.withValues(
                  alpha: AppDimensions.alphaOutlineStrong,
                );
          return BorderSide(
            color: borderColor,
            width: AppDimensions.borderWidthMedium,
          );
        },
      ),
      overlayColor: _interactionColor(colors.secondary),
    );
  }

  ButtonStyle _outlineStyle(ColorScheme colors) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return Colors.transparent;
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return colors.surfaceContainer;
        }
        return colors.surfaceContainerLow;
      }),
      foregroundColor: _foregroundProperty(colors.primary),
      side: _borderProperty(
        focusColor: colors.primary.withValues(alpha: AppDimensions.alphaHalf),
        baseResolver: (Set<WidgetState> states) {
          final Color borderColor = states.contains(WidgetState.disabled)
              ? _disabled(colors.outline)
              : colors.outline;
          return BorderSide(
            color: borderColor,
            width: AppDimensions.borderWidthDefault,
          );
        },
      ),
      overlayColor: _interactionColor(colors.secondary),
    );
  }

  ButtonStyle _ghostStyle(ColorScheme colors) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return Colors.transparent;
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return colors.surfaceContainer;
        }
        return Colors.transparent;
      }),
      foregroundColor: _foregroundProperty(colors.onSurface),
      side: _borderProperty(
        focusColor: colors.primary.withValues(alpha: AppDimensions.alphaHalf),
        baseResolver: (_) => BorderSide.none,
      ),
      overlayColor: _interactionColor(colors.secondary),
    );
  }

  ButtonStyle _destructiveStyle(ColorScheme colors) {
    final bool isDark = colors.brightness == Brightness.dark;
    final Color foreground = isDark ? colors.onErrorContainer : colors.error;

    final double baseOpacity = isDark
        ? AppDimensions.alphaDarkDestructive
        : AppDimensions.alphaDestructiveLight;
    final double hoverOpacity = isDark
        ? AppDimensions.alphaErrorBorder
        : AppDimensions.alphaHoverLight;
    final double pressedOpacity = isDark
        ? AppDimensions.alphaPressedDark
        : AppDimensions.alphaPressedLight;
    final double enabledBorderAlpha = isDark
        ? AppDimensions.alphaErrorBorderDark
        : AppDimensions.alphaErrorBorder;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return colors.error.withValues(
            alpha: baseOpacity * AppDimensions.alphaHalf,
          );
        }
        if (states.contains(WidgetState.pressed)) {
          return colors.error.withValues(alpha: pressedOpacity);
        }
        if (states.contains(WidgetState.hovered)) {
          return colors.error.withValues(alpha: hoverOpacity);
        }
        return colors.error.withValues(alpha: baseOpacity);
      }),
      foregroundColor: _foregroundProperty(foreground),
      side: _borderProperty(
        focusColor: colors.error,
        baseResolver: (Set<WidgetState> states) {
          final double borderAlpha = states.contains(WidgetState.disabled)
              ? AppDimensions.alphaDisabledBorder
              : enabledBorderAlpha;
          return BorderSide(
            color: colors.error.withValues(alpha: borderAlpha),
            width: AppDimensions.borderWidthSubtle,
          );
        },
      ),
      overlayColor: _interactionColor(foreground),
    );
  }

  ButtonStyle _destructiveSolidStyle(ColorScheme colors) {
    final bool isDark = colors.brightness == Brightness.dark;
    final Color fill = isDark ? colors.error : colors.onErrorContainer;
    final Color foreground = colors.onError;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return _disabled(fill);
        }
        if (states.contains(WidgetState.pressed)) {
          return fill.withValues(alpha: AppDimensions.alphaPressedFill);
        }
        if (states.contains(WidgetState.hovered)) {
          return fill.withValues(alpha: AppDimensions.alphaHoverFill);
        }
        return fill;
      }),
      foregroundColor: _foregroundProperty(foreground),
      side: _borderProperty(focusColor: colors.error),
      overlayColor: _interactionColor(foreground),
    );
  }

  ButtonStyle _destructiveGhostStyle(ColorScheme colors) {
    final bool isDark = colors.brightness == Brightness.dark;
    final Color foreground = isDark ? colors.error : colors.onErrorContainer;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return Colors.transparent;
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return colors.errorContainer;
        }
        return Colors.transparent;
      }),
      foregroundColor: _foregroundProperty(foreground),
      side: _borderProperty(
        focusColor: colors.error,
        baseResolver: (_) => BorderSide.none,
      ),
      overlayColor: _interactionColor(foreground),
    );
  }

  ButtonStyle _buildStyle(BuildContext context) {
    final ButtonStyle defaultStyle = ButtonStyle(
      textStyle: WidgetStatePropertyAll<TextStyle?>(_textStyle(context)),
      minimumSize: WidgetStatePropertyAll<Size>(
        Size(isExpanded ? double.infinity : 0, _minimumHeight),
      ),
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        padding ?? _defaultPadding,
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: _borderRadius),
      ),
      elevation: const WidgetStatePropertyAll<double>(0),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      animationDuration: Duration.zero,
      splashFactory: InkRipple.splashFactory,
      enableFeedback: true,
    );

    final ButtonStyle baseStyle = _buildVariantStyle(
      context,
    ).merge(defaultStyle);

    return style != null ? style!.merge(baseStyle) : baseStyle;
  }

  WidgetStateProperty<Color?> _interactionColor(Color color) {
    return WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return Colors.transparent;
      }
      if (states.contains(WidgetState.pressed)) {
        return color.withValues(alpha: AppDimensions.alphaPressedOverlay);
      }
      if (states.contains(WidgetState.hovered)) {
        return color.withValues(alpha: AppDimensions.alphaHoverOverlay);
      }
      if (states.contains(WidgetState.focused)) {
        return color.withValues(alpha: AppDimensions.alphaFocusOverlay);
      }
      return Colors.transparent;
    });
  }

  Widget _buildContent() {
    final double iconGap = size == KButtonSize.extraSmall
        ? AppStyle.s1
        : AppStyle.s2;
    final List<Widget> children = <Widget>[
      if (prefixIcon != null) ...<Widget>[
        _buildIcon(prefixIcon!),
        SizedBox(width: iconGap),
      ],
      child,
      if (suffixIcon != null) ...<Widget>[
        SizedBox(width: iconGap),
        _buildIcon(suffixIcon!),
      ],
    ];

    if (children.length == 1) {
      return children.first;
    }

    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  Widget _buildIcon(Widget icon) {
    return ExcludeSemantics(
      child: IconTheme.merge(
        data: IconThemeData(size: _iconSize),
        child: icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget button = ConstrainedBox(
      constraints: constraints ?? const BoxConstraints(),
      child: TextButton(
        onLongPress: onLongPressed,
        onPressed: onPressed,
        style: _buildStyle(context),
        child: _buildContent(),
      ),
    );

    if (isExpanded) {
      button = SizedBox(width: double.infinity, child: button);
    }

    if (semanticsLabel != null) {
      button = Semantics(
        button: true,
        enabled: onPressed != null || onLongPressed != null,
        label: semanticsLabel,
        child: button,
      );
    }

    if (tooltip != null) {
      button = Tooltip(message: tooltip, child: button);
    }

    return button;
  }
}

class KeysiIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final KButtonVariant variant;
  final KIconButtonShape shape;
  final KButtonSize size;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final double? buttonSize;

  const KeysiIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    this.onPressed,
    this.variant = KButtonVariant.outline,
    this.shape = KIconButtonShape.rounded,
    this.size = KButtonSize.medium,
    this.iconSize,
    this.padding,
    this.buttonSize,
  });

  double get _resolvedIconSize {
    if (iconSize != null) {
      return iconSize!;
    }
    return switch (size) {
      KButtonSize.extraSmall => AppStyle.iconSizeXS,
      KButtonSize.small => AppDimensions.compactIconSize,
      KButtonSize.medium => AppStyle.iconSizeMD,
      KButtonSize.large => AppStyle.iconSizeMD,
    };
  }

  EdgeInsetsGeometry get _resolvedPadding {
    if (padding != null) {
      return padding!;
    }
    return switch (size) {
      KButtonSize.extraSmall => const EdgeInsets.all(AppStyle.s1),
      KButtonSize.small => const EdgeInsets.all(AppStyle.s2),
      KButtonSize.medium => const EdgeInsets.all(AppStyle.s3),
      KButtonSize.large => const EdgeInsets.all(AppStyle.s4),
    };
  }

  OutlinedBorder get _resolvedShape {
    return switch (shape) {
      KIconButtonShape.rounded => RoundedRectangleBorder(
        borderRadius: AppStyle.borderRadiusXL,
      ),
      KIconButtonShape.circle => const CircleBorder(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isDark = colors.brightness == Brightness.dark;

    final Color backgroundColor = switch (variant) {
      KButtonVariant.primary => colors.secondary,
      KButtonVariant.secondary => colors.surface,
      KButtonVariant.tonal =>
        isDark ? colors.surfaceContainerHighest : colors.surfaceContainer,
      KButtonVariant.outline => colors.surfaceContainerLow,
      KButtonVariant.ghost => Colors.transparent,
      KButtonVariant.destructive => colors.errorContainer,
      KButtonVariant.destructiveSolid =>
        isDark ? colors.error : colors.onErrorContainer,
      KButtonVariant.destructiveGhost => Colors.transparent,
    };

    final Color foregroundColor = switch (variant) {
      KButtonVariant.primary => colors.onSecondary,
      KButtonVariant.secondary ||
      KButtonVariant.tonal ||
      KButtonVariant.outline ||
      KButtonVariant.ghost => colors.secondary,
      KButtonVariant.destructive =>
        isDark ? colors.onErrorContainer : colors.error,
      KButtonVariant.destructiveSolid => colors.onError,
      KButtonVariant.destructiveGhost =>
        isDark ? colors.error : colors.onErrorContainer,
    };

    final BorderSide? side = switch (variant) {
      KButtonVariant.primary ||
      KButtonVariant.ghost ||
      KButtonVariant.destructiveSolid ||
      KButtonVariant.destructiveGhost => null,
      KButtonVariant.secondary || KButtonVariant.tonal => BorderSide(
        color: colors.outline.withValues(
          alpha: AppDimensions.alphaOutlineStrong,
        ),
      ),
      KButtonVariant.outline => BorderSide(
        color: colors.outline.withValues(
          alpha: AppDimensions.alphaOutlineStrong,
        ),
        width: AppDimensions.borderWidthDefault,
      ),
      KButtonVariant.destructive => BorderSide(
        color: colors.error.withValues(
          alpha: isDark
              ? AppDimensions.alphaErrorBorderDark
              : AppDimensions.alphaErrorBorder,
        ),
        width: AppDimensions.borderWidthSubtle,
      ),
    };

    final BoxConstraints? constraints = buttonSize != null
        ? BoxConstraints.tightFor(width: buttonSize, height: buttonSize)
        : null;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: constraints,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        disabledBackgroundColor: backgroundColor == Colors.transparent
            ? Colors.transparent
            : backgroundColor.withValues(
                alpha: AppDimensions.alphaDisabledSurface,
              ),
        disabledForegroundColor: foregroundColor.withValues(
          alpha: AppDimensions.alphaDisabled,
        ),
        shape: _resolvedShape,
        padding: _resolvedPadding,
        side: side,
      ),
      icon: Icon(icon, size: _resolvedIconSize),
    );
  }
}

class KeysiChoiceChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final KButtonSize size;
  final EdgeInsetsGeometry? padding;

  const KeysiChoiceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.size = KButtonSize.medium,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final BorderRadius radius = AppStyle.borderRadiusPill;
    final EdgeInsetsGeometry resolvedPadding =
        padding ??
        switch (size) {
          KButtonSize.extraSmall ||
          KButtonSize.small => const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingCozy,
            vertical: AppDimensions.spacingCompact,
          ),
          KButtonSize.medium || KButtonSize.large => const EdgeInsets.symmetric(
            horizontal: AppStyle.s5,
            vertical: AppStyle.s3,
          ),
        };
    final TextStyle? labelStyle = switch (size) {
      KButtonSize.extraSmall ||
      KButtonSize.small => context.textTheme.labelMedium?.copyWith(
        color: isSelected ? colors.onSecondary : colors.onSurface,
      ),
      KButtonSize.medium ||
      KButtonSize.large => context.textTheme.titleSmall?.copyWith(
        color: isSelected ? colors.onSecondary : colors.onSurface,
      ),
    };

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: isSelected ? colors.secondary : colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected
                ? colors.secondary
                : colors.outline.withValues(
                    alpha: AppDimensions.alphaOutlineStrong,
                  ),
            width: AppDimensions.borderWidthMedium,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: resolvedPadding,
            child: Text(label, style: labelStyle),
          ),
        ),
      ),
    );
  }
}

class KeysiListButton extends StatelessWidget {
  final Key? buttonKey;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool isDestructive;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final double minHeight;
  final String? semanticsLabel;

  const KeysiListButton({
    super.key,
    this.buttonKey,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.isDestructive = false,
    this.padding,
    this.margin,
    this.borderRadius,
    this.minHeight = AppDimensions.listButtonMinHeight,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isDark = colors.brightness == Brightness.dark;
    final bool isEnabled = onTap != null || onLongPress != null;
    final BorderRadius resolvedRadius = borderRadius ?? AppStyle.borderRadiusXL;

    final Color backgroundColor = isSelected
        ? colors.surface
        : Colors.transparent;
    final Color titleColor = isDestructive
        ? (isDark ? colors.error : colors.onErrorContainer)
        : !isEnabled
        ? colors.onSurfaceVariant
        : isSelected
        ? colors.primary
        : colors.onSurface;
    final BorderSide borderSide = isSelected
        ? BorderSide(
            color: colors.outline.withValues(
              alpha: AppDimensions.alphaOutlineDialog,
            ),
            width: AppDimensions.borderWidthSubtle,
          )
        : BorderSide.none;

    Widget content = Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      label: semanticsLabel ?? title,
      child: Material(
        color: backgroundColor,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: resolvedRadius,
          side: borderSide,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: buttonKey,
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: resolvedRadius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding:
                  padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppStyle.s4,
                    vertical: AppStyle.s3,
                  ),
              child: Row(
                spacing: AppStyle.s3,
                children: <Widget>[
                  ?leading,
                  Expanded(
                    child: subtitle == null
                        ? Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: titleColor,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            spacing: AppStyle.s1,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall?.copyWith(
                                  color: titleColor,
                                ),
                              ),
                              Text(
                                subtitle!,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    return content;
  }
}
