import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/app_overlay.dart';
import 'package:keysi_notes/features/notes/views/components/expandable_fab_item.dart';

class ExpandableFab extends StatefulWidget {
  final IconData icon;
  final Widget child;
  final List<ExpandableFabItem> children;
  final bool visible;

  const ExpandableFab({
    super.key,
    required this.icon,
    required this.children,
    required this.child,
    this.visible = true,
  });

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _animation;
  bool _open = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: AppDimensions.animationDuration,
      value: _open ? 1 : 0,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: AppDimensions.fabAnimationCurve,
      reverseCurve: AppDimensions.fabReverseCurve,
    );
  }

  @override
  void dispose() {
    AppOverlay.hide();
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    _open ? _close() : _openFab();
  }

  void _openFab() {
    setState(() => _open = true);
    _controller.forward();

    AppOverlay.show(
      context,
      onBackdropTap: _close,
      foreground: SafeArea(
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(AppStyle.s5),
            child: Material(
              type: MaterialType.transparency,
              child: _buildFabStack(),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _close() async {
    if (!_open || !mounted) return;

    AppOverlay.hide();
    setState(() => _open = false);
    await _controller.reverse();
  }

  @override
  void didUpdateWidget(covariant ExpandableFab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.visible && oldWidget.visible && _open) {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        IgnorePointer(
          ignoring: !widget.visible || _open,
          child: Visibility(
            visible: !_open,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: AnimatedScale(
              scale: widget.visible ? 1 : 0,
              duration: AppDimensions.animationDuration,
              curve: AppDimensions.defaultAnimationCurve,
              alignment: Alignment.bottomRight,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppStyle.s5),
                    child: _buildFabStack(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFabStack() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        ...widget.children.reversed.map(
          (ExpandableFabItem item) => Padding(
            padding: const EdgeInsets.only(bottom: AppStyle.s4),
            child: ExpandingActionButton(
              slideAnimation: _animation,
              item: item,
              onClose: _toggle,
            ),
          ),
        ),
        _MainFabButton(
          animation: _animation,
          icon: widget.icon,
          isOpen: _open,
          onTap: _toggle,
        ),
      ],
    );
  }
}

class _MainFabButton extends StatelessWidget {
  final Animation<double> animation;
  final IconData icon;
  final bool isOpen;
  final VoidCallback onTap;

  const _MainFabButton({
    required this.animation,
    required this.icon,
    required this.isOpen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String tooltip = isOpen
        ? AppStrings.closeCreateMenuTooltip
        : AppStrings.createMenuTooltip;

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, _) {
        final double t = animation.value;
        final double size = lerpDouble(
          AppDimensions.fabSizeClosed,
          AppDimensions.fabSizeOpen,
          t,
        )!;
        final double radius = lerpDouble(
          AppDimensions.fabRadiusClosed,
          AppDimensions.fabRadiusOpen,
          t,
        )!;
        final double angle = lerpDouble(
          0,
          AppDimensions.fabIconRotationAngle,
          t,
        )!;
        final double colorT = t.clamp(0, 1);
        final ColorScheme colors = context.colors;

        final Color background = Color.lerp(
          colors.secondary,
          colors.surfaceContainerLow,
          colorT,
        )!;
        final Color iconColor = Color.lerp(
          colors.onSecondary,
          colors.primary,
          colorT,
        )!;
        final Color borderColor = Color.lerp(
          colors.secondary,
          colors.outline,
          colorT,
        )!;
        final BorderRadius borderRadius = BorderRadius.circular(radius);

        return SizedBox(
          width: AppDimensions.fabSizeClosed,
          height: AppDimensions.fabSizeClosed,
          child: Align(
            alignment: Alignment.topRight,
            child: Tooltip(
              message: tooltip,
              child: Semantics(
                button: true,
                expanded: isOpen,
                label: tooltip,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Material(
                    color: background,
                    surfaceTintColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: borderRadius,
                      side: BorderSide(
                        color: borderColor,
                        width: AppDimensions.borderWidthCard,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: borderRadius,
                      child: Center(
                        child: Transform.rotate(
                          angle: angle,
                          child: Icon(icon, color: iconColor),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
