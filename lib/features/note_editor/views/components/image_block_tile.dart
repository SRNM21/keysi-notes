import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/shared/views/components/note_image_display.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ImageBlockTile extends StatelessWidget {
  final NoteBlock block;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onToggleSize;
  final VoidCallback onViewFullScreen;
  final VoidCallback onDelete;

  const ImageBlockTile({
    super.key,
    required this.block,
    required this.isSelected,
    required this.onSelect,
    required this.onToggleSize,
    required this.onViewFullScreen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String? mediaId = block.imageId;
    if (mediaId == null || mediaId.isEmpty) {
      return const SizedBox.shrink();
    }

    final double targetScale = block.isImageMinimized
        ? AppDimensions.editorImageMinimizedScale
        : AppDimensions.editorImageFullScale;
    final double overlayInset = block.isImageMinimized
        ? AppStyle.s2
        : AppStyle.s3;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppStyle.s2),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double fullWidth =
              constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : AppDimensions.editorImageMaxHeight;
          final double fullHeight = _resolveHeight(fullWidth);

          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: targetScale),
              duration: AppDimensions.animationDuration,
              curve: AppDimensions.defaultAnimationCurve,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isSelected ? onViewFullScreen : onSelect,
                child: NoteImageDisplay(
                  mediaId: mediaId,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              builder:
                  (BuildContext context, double scale, Widget? imageChild) {
                    final double displayWidth = fullWidth * scale;
                    final double displayHeight = fullHeight * scale;

                    return SizedBox(
                      width: displayWidth,
                      height: displayHeight,
                      child: AnimatedContainer(
                        duration: AppDimensions.shortAnimationDuration,
                        curve: AppDimensions.defaultAnimationCurve,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: AppStyle.borderRadiusXL,
                        ),
                        foregroundDecoration: BoxDecoration(
                          borderRadius: AppStyle.borderRadiusXL,
                          border: Border.all(
                            color: isSelected
                                ? colors.secondary
                                : colors.outline.withValues(
                                    alpha: AppDimensions.alphaOutlineCard,
                                  ),
                            width: isSelected
                                ? AppDimensions.borderWidthFocusRing
                                : AppDimensions.borderWidthThin,
                          ),
                        ),
                        child: Stack(
                          children: <Widget>[
                            Positioned.fill(child: imageChild!),
                            if (isSelected)
                              PositionedDirectional(
                                top: overlayInset,
                                end: overlayInset,
                                child: _ImageOverlayActions(
                                  isMinimized: block.isImageMinimized,
                                  onToggleSize: onToggleSize,
                                  onViewFullScreen: onViewFullScreen,
                                  onDelete: onDelete,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
            ),
          );
        },
      ),
    );
  }

  double _resolveHeight(double maxWidth) {
    final int? width = block.imageWidth;
    final int? height = block.imageHeight;
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return AppDimensions.editorImageMaxHeight;
    }

    final double aspectRatio =
        width != null && height != null && width > 0 && height > 0
        ? width / height
        : AppDimensions.editorImageFallbackAspectRatio;

    final double clampedAspect =
        aspectRatio < AppDimensions.editorImageMinAspectRatio
        ? AppDimensions.editorImageMinAspectRatio
        : aspectRatio;

    final double computedHeight = maxWidth / clampedAspect;
    return computedHeight.clamp(
      AppDimensions.editorImageMinHeight,
      AppDimensions.editorImageMaxHeight,
    );
  }
}

class _ImageOverlayActions extends StatelessWidget {
  final bool isMinimized;
  final VoidCallback onToggleSize;
  final VoidCallback onViewFullScreen;
  final VoidCallback onDelete;

  const _ImageOverlayActions({
    required this.isMinimized,
    required this.onToggleSize,
    required this.onViewFullScreen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return TextFieldTapRegion(
      child: Focus(
        canRequestFocus: false,
        descendantsAreFocusable: false,
        child: Container(
          padding: const EdgeInsets.all(AppStyle.s1),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: AppStyle.borderRadiusPill,
            border: Border.all(
              color: colors.outline.withValues(
                alpha: AppDimensions.alphaOutlineStrong,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppStyle.s1,
            children: <Widget>[
              _ImageOverlayButton(
                tooltip: isMinimized
                    ? AppStrings.maximizeImageTooltip
                    : AppStrings.minimizeImageTooltip,
                icon: isMinimized
                    ? LucideIcons.maximize2600
                    : LucideIcons.minimize2600,
                iconColor: colors.onSurface,
                onTap: onToggleSize,
                animateIconChange: true,
              ),
              _ImageOverlayButton(
                tooltip: AppStrings.viewImageTooltip,
                icon: LucideIcons.fullscreen600,
                iconColor: colors.onSurface,
                onTap: onViewFullScreen,
              ),
              _ImageOverlayButton(
                tooltip: AppStrings.removeImageTooltip,
                icon: LucideIcons.trash2600,
                iconColor: colors.error,
                onTap: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageOverlayButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final bool animateIconChange;

  const _ImageOverlayButton({
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.animateIconChange = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = Icon(
      icon,
      key: ValueKey<IconData>(icon),
      size: AppStyle.iconSizeXS,
      color: iconColor,
    );

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: Colors.transparent,
          borderRadius: AppStyle.borderRadiusPill,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            canRequestFocus: false,
            onTap: onTap,
            borderRadius: AppStyle.borderRadiusPill,
            child: SizedBox.square(
              dimension: AppDimensions.editorImageActionButtonSize,
              child: Center(
                child: animateIconChange
                    ? AnimatedSwitcher(
                        duration: AppDimensions.shortAnimationDuration,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: child,
                              );
                            },
                        child: iconWidget,
                      )
                    : iconWidget,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
