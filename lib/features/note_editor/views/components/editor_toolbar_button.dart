import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EditorToolbarButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isActive;
  final bool isToggle;
  final bool isLoading;
  final bool isStandalone;

  const EditorToolbarButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.isActive = false,
    this.isToggle = false,
    this.isLoading = false,
    this.isStandalone = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isEnabled = onPressed != null && !isLoading;
    final Duration animationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDimensions.shortAnimationDuration;

    final Color iconColor = !isEnabled
        ? colors.onSurfaceVariant.withValues(alpha: AppDimensions.alphaDisabled)
        : isActive
        ? colors.onPrimary
        : colors.onSurface;

    final Color splashColor = isActive
        ? colors.onPrimary.withValues(alpha: AppDimensions.alphaSplash)
        : colors.primary.withValues(alpha: AppDimensions.alphaSplash);
    final Color highlightColor = isActive
        ? colors.onPrimary.withValues(alpha: AppDimensions.alphaHoverOverlay)
        : colors.primary.withValues(alpha: AppDimensions.alphaFocusOverlay);

    final Widget content = ExcludeSemantics(
      child: isLoading
          ? SizedBox.square(
              dimension: AppStyle.iconSizeXS,
              child: CircularProgressIndicator(
                strokeWidth: AppDimensions.loadingIndicatorStrokeWidth,
                color: colors.primary,
              ),
            )
          : Icon(icon, size: AppStyle.iconSizeSM, color: iconColor),
    );

    final Widget buttonBody = isStandalone
        ? AnimatedContainer(
            duration: animationDuration,
            curve: AppDimensions.defaultAnimationCurve,
            width: AppDimensions.editorToolbarButtonSize,
            height: AppDimensions.editorToolbarButtonSize,
            decoration: BoxDecoration(
              color: isActive ? colors.primary : colors.surfaceContainerLow,
              borderRadius: AppStyle.borderRadiusPill,
              border: Border.all(
                color: isActive
                    ? colors.primary
                    : colors.outline.withValues(
                        alpha: AppDimensions.alphaOutlineStrong,
                      ),
                width: AppDimensions.borderWidthMedium,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                canRequestFocus: false,
                onTap: isEnabled ? onPressed : null,
                borderRadius: AppStyle.borderRadiusPill,
                splashColor: splashColor,
                highlightColor: highlightColor,
                child: Center(child: content),
              ),
            ),
          )
        : SizedBox.square(
            dimension: AppDimensions.editorToolbarButtonSize,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedContainer(
                  duration: animationDuration,
                  curve: AppDimensions.defaultAnimationCurve,
                  width: AppDimensions.editorToolbarButtonVisualWidth,
                  height: AppDimensions.editorToolbarButtonVisualHeight,
                  decoration: BoxDecoration(
                    color: isActive ? colors.primary : Colors.transparent,
                    borderRadius: AppStyle.borderRadiusPill,
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      canRequestFocus: false,
                      onTap: isEnabled ? onPressed : null,
                      borderRadius: AppStyle.borderRadiusPill,
                      splashColor: splashColor,
                      highlightColor: highlightColor,
                      child: Center(child: content),
                    ),
                  ),
                ),
              ],
            ),
          );

    return Semantics(
      container: true,
      button: true,
      enabled: isEnabled,
      toggled: isToggle ? isActive : null,
      label: tooltip,
      child: _EditorToolbarTooltip(message: tooltip, child: buttonBody),
    );
  }
}

class EditorToolbarFormatTrigger extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onPressed;
  final bool hasActiveFormatting;

  const EditorToolbarFormatTrigger({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.hasActiveFormatting = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isEnabled = onPressed != null;
    final bool isHighlighted = isEnabled && hasActiveFormatting;
    final Duration animationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDimensions.shortAnimationDuration;

    final Color backgroundColor = !isEnabled
        ? colors.surfaceContainer.withValues(
            alpha: AppDimensions.alphaDisabledSurface,
          )
        : isHighlighted
        ? colors.surfaceContainerLow
        : colors.surfaceContainer;

    final Color borderColor = !isEnabled
        ? colors.outline.withValues(alpha: AppDimensions.alphaDisabled)
        : isHighlighted
        ? colors.primary
        : colors.outline.withValues(alpha: AppDimensions.alphaOutlineStrong);

    final double borderWidth = isHighlighted
        ? AppDimensions.borderWidthCheckbox
        : AppDimensions.borderWidthMedium;

    final Color iconColor = !isEnabled
        ? colors.onSurfaceVariant.withValues(alpha: AppDimensions.alphaDisabled)
        : isHighlighted
        ? colors.primary
        : colors.onSurface;

    final Color chevronColor = !isEnabled
        ? colors.onSurfaceVariant.withValues(alpha: AppDimensions.alphaDisabled)
        : isHighlighted
        ? colors.primary
        : colors.onSurfaceVariant;

    return Semantics(
      container: true,
      button: true,
      enabled: isEnabled,
      expanded: false,
      value: isHighlighted ? AppStrings.formatToolbarActiveValue : null,
      label: tooltip,
      child: _EditorToolbarTooltip(
        message: tooltip,
        child: AnimatedContainer(
          duration: animationDuration,
          curve: AppDimensions.defaultAnimationCurve,
          height: AppDimensions.editorToolbarButtonSize,
          constraints: const BoxConstraints(
            minWidth: AppDimensions.editorToolbarFormatTriggerWidth,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: AppStyle.borderRadiusPill,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              canRequestFocus: false,
              onTap: onPressed,
              borderRadius: AppStyle.borderRadiusPill,
              splashColor: colors.primary.withValues(
                alpha: AppDimensions.alphaSplash,
              ),
              highlightColor: colors.primary.withValues(
                alpha: AppDimensions.alphaFocusOverlay,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingSnug,
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppStyle.s3,
                    children: <Widget>[
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Icon(
                            LucideIcons.type600,
                            size: AppStyle.iconSizeSM,
                            color: iconColor,
                          ),
                          if (isHighlighted)
                            PositionedDirectional(
                              top: -AppStyle.s1,
                              end: -AppStyle.s2,
                              child: Container(
                                key: const Key(
                                  AppStrings.editorFormatActiveDotKey,
                                ),
                                width: AppDimensions.editorToolbarActiveDotSize,
                                height:
                                    AppDimensions.editorToolbarActiveDotSize,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Icon(
                        LucideIcons.chevronRight600,
                        size: AppDimensions.buttonIconSizeXS,
                        color: chevronColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorToolbarTooltip extends StatelessWidget {
  final String message;
  final Widget child;

  const _EditorToolbarTooltip({required this.message, required this.child});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isDark = colors.brightness == Brightness.dark;
    final Color tooltipBackground = isDark
        ? colors.surfaceContainerHighest
        : colors.onSurface;
    final Color tooltipForeground = isDark
        ? colors.onSurface
        : colors.surfaceContainerLow;

    return Tooltip(
      message: message,
      excludeFromSemantics: true,
      preferBelow: false,
      verticalOffset: AppDimensions.editorToolbarTooltipOffset,
      margin: const EdgeInsets.symmetric(horizontal: AppStyle.s4),
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s4,
        vertical: AppDimensions.spacingCompact,
      ),
      decoration: BoxDecoration(
        color: tooltipBackground,
        borderRadius: AppStyle.borderRadiusPill,
        border: isDark
            ? Border.all(
                color: colors.outline.withValues(
                  alpha: AppDimensions.alphaOutlineStrong,
                ),
              )
            : null,
      ),
      textStyle: context.textTheme.labelMedium?.copyWith(
        color: tooltipForeground,
      ),
      child: child,
    );
  }
}
