import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/keysi_dialog.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/note_image_display.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NoteImageLightbox extends StatefulWidget {
  final String mediaId;
  final VoidCallback? onDelete;

  const NoteImageLightbox({super.key, required this.mediaId, this.onDelete});

  static Future<void> show(
    BuildContext context, {
    required String mediaId,
    VoidCallback? onDelete,
  }) {
    return KeysiDialog.showFullScreenDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) =>
          NoteImageLightbox(mediaId: mediaId, onDelete: onDelete),
    );
  }

  @override
  State<NoteImageLightbox> createState() => _NoteImageLightboxState();
}

class _NoteImageLightboxState extends State<NoteImageLightbox>
    with SingleTickerProviderStateMixin {
  late final TransformationController _transformationController;
  late final AnimationController _animationController;
  Animation<Matrix4>? _matrixAnimation;

  Matrix4 _startMatrix = Matrix4.identity();
  Offset _startFocalPoint = Offset.zero;
  double _startGestureScale = 1;
  int _activePointerCount = 0;
  Offset _doubleTapPosition = Offset.zero;
  Size _viewportSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _animationController =
        AnimationController(
          vsync: this,
          duration: AppDimensions.animationDuration,
        )..addListener(() {
          final Animation<Matrix4>? animation = _matrixAnimation;
          if (animation != null) {
            _transformationController.value = animation.value;
          }
        });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  double _scaleOf(Matrix4 matrix) => matrix.getMaxScaleOnAxis();

  Offset _translationOf(Matrix4 matrix) =>
      Offset(matrix.storage[12], matrix.storage[13]);

  Matrix4 _buildMatrix(double scale, double tx, double ty) {
    return Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Matrix4 _clampTransform({
    required double scale,
    required double tx,
    required double ty,
    required Size viewport,
  }) {
    if (viewport.isEmpty) {
      return _buildMatrix(scale, tx, ty);
    }

    if (scale <= AppDimensions.lightboxMinScale) {
      final double centeredTx = viewport.width * (1 - scale) / 2;
      final double centeredTy = viewport.height * (1 - scale) / 2;
      return _buildMatrix(scale, centeredTx, centeredTy);
    }

    final double minTx = viewport.width * (1 - scale);
    final double minTy = viewport.height * (1 - scale);
    final double clampedTx = tx.clamp(minTx, 0).toDouble();
    final double clampedTy = ty.clamp(minTy, 0).toDouble();
    return _buildMatrix(scale, clampedTx, clampedTy);
  }

  void _animateToMatrix(Matrix4 target) {
    _matrixAnimation =
        Matrix4Tween(
          begin: _transformationController.value.clone(),
          end: target,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: AppDimensions.defaultAnimationCurve,
          ),
        );
    unawaited(_animationController.forward(from: 0));
  }

  void _onScaleStart(ScaleStartDetails details) {
    _animationController.stop();
    _startMatrix = _transformationController.value.clone();
    _startFocalPoint = details.localFocalPoint;
    _startGestureScale = 1;
    _activePointerCount = details.pointerCount;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount != _activePointerCount) {
      _startMatrix = _transformationController.value.clone();
      _startFocalPoint = details.localFocalPoint;
      _startGestureScale = details.scale == 0 ? 1 : details.scale;
      _activePointerCount = details.pointerCount;
      return;
    }

    final double startScale = _scaleOf(_startMatrix);
    final Offset startTranslation = _translationOf(_startMatrix);
    final double relativeScale = details.scale / _startGestureScale;
    final double targetScale = (startScale * relativeScale).clamp(
      AppDimensions.lightboxRubberBandMinScale,
      AppDimensions.lightboxMaxScale,
    );

    final Offset scenePoint = Offset(
      (_startFocalPoint.dx - startTranslation.dx) / startScale,
      (_startFocalPoint.dy - startTranslation.dy) / startScale,
    );
    final double nextTx =
        details.localFocalPoint.dx - scenePoint.dx * targetScale;
    final double nextTy =
        details.localFocalPoint.dy - scenePoint.dy * targetScale;

    _transformationController.value = _clampTransform(
      scale: targetScale,
      tx: nextTx,
      ty: nextTy,
      viewport: _viewportSize,
    );
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _activePointerCount = 0;
    final double currentScale = _scaleOf(_transformationController.value);
    if (currentScale < AppDimensions.lightboxMinScale) {
      _animateToMatrix(Matrix4.identity());
    }
  }

  void _onDoubleTapDown(TapDownDetails details) {
    _doubleTapPosition = details.localPosition;
  }

  void _onDoubleTap() {
    _animationController.stop();
    final double currentScale = _scaleOf(_transformationController.value);
    if (currentScale > AppDimensions.lightboxZoomResetThreshold) {
      _animateToMatrix(Matrix4.identity());
      return;
    }

    final double targetScale = AppDimensions.lightboxDoubleTapScale;
    final Offset currentTranslation = _translationOf(
      _transformationController.value,
    );
    final Offset scenePoint = Offset(
      (_doubleTapPosition.dx - currentTranslation.dx) / currentScale,
      (_doubleTapPosition.dy - currentTranslation.dy) / currentScale,
    );
    final double nextTx = _doubleTapPosition.dx - scenePoint.dx * targetScale;
    final double nextTy = _doubleTapPosition.dy - scenePoint.dy * targetScale;

    _animateToMatrix(
      _clampTransform(
        scale: targetScale,
        tx: nextTx,
        ty: nextTy,
        viewport: _viewportSize,
      ),
    );
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is PointerScaleEvent) {
      _applyFocalScale(event.scale, event.localPosition);
    } else if (event is PointerScrollEvent && event.scrollDelta.dy != 0) {
      final double scaleFactor = math.exp(
        -event.scrollDelta.dy / AppDimensions.lightboxScrollScaleDivisor,
      );
      _applyFocalScale(scaleFactor, event.localPosition);
    }
  }

  void _applyFocalScale(double factor, Offset focalPoint) {
    _animationController.stop();
    final Matrix4 current = _transformationController.value;
    final double currentScale = _scaleOf(current);
    final Offset currentTranslation = _translationOf(current);
    final double targetScale = (currentScale * factor).clamp(
      AppDimensions.lightboxMinScale,
      AppDimensions.lightboxMaxScale,
    );

    final Offset scenePoint = Offset(
      (focalPoint.dx - currentTranslation.dx) / currentScale,
      (focalPoint.dy - currentTranslation.dy) / currentScale,
    );
    final double nextTx = focalPoint.dx - scenePoint.dx * targetScale;
    final double nextTy = focalPoint.dy - scenePoint.dy * targetScale;

    _transformationController.value = _clampTransform(
      scale: targetScale,
      tx: nextTx,
      ty: nextTy,
      viewport: _viewportSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Scaffold(
      key: const Key(AppStrings.imageLightboxKey),
      backgroundColor: colors.surface.withValues(
        alpha: AppDimensions.alphaHoverFill,
      ),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                _viewportSize = constraints.biggest;

                return Listener(
                  onPointerSignal: _onPointerSignal,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: _onScaleStart,
                    onScaleUpdate: _onScaleUpdate,
                    onScaleEnd: _onScaleEnd,
                    onDoubleTapDown: _onDoubleTapDown,
                    onDoubleTap: _onDoubleTap,
                    child: ClipRect(
                      child: ValueListenableBuilder<Matrix4>(
                        valueListenable: _transformationController,
                        child: SizedBox.expand(
                          child: NoteImageDisplay(mediaId: widget.mediaId),
                        ),
                        builder:
                            (
                              BuildContext context,
                              Matrix4 matrix,
                              Widget? child,
                            ) {
                              return Transform(transform: matrix, child: child);
                            },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppStyle.s5,
                  vertical: AppStyle.s3,
                ),
                child: Row(
                  children: <Widget>[
                    KeysiIconButton(
                      icon: LucideIcons.x600,
                      tooltip: AppStrings.closeTooltip,
                      variant: KButtonVariant.secondary,
                      onPressed: () => NavigationUtils.pop(context),
                    ),
                    const Spacer(),
                    if (widget.onDelete != null)
                      KeysiIconButton(
                        icon: LucideIcons.trash2600,
                        tooltip: AppStrings.removeImageTooltip,
                        variant: KButtonVariant.destructive,
                        onPressed: () {
                          NavigationUtils.pop(context);
                          widget.onDelete!();
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
