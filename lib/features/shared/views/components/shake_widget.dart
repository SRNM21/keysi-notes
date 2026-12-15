import 'dart:math';

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';

class ShakeWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double deltaX;
  final Curve curve;

  const ShakeWidget({
    super.key,
    required this.child,
    this.duration = AppDimensions.shakeAnimationDuration,
    this.deltaX = AppDimensions.shakeDeltaX,
    this.curve = AppDimensions.shakeCurve,
  });

  @override
  State<ShakeWidget> createState() => ShakeWidgetState();
}

class ShakeWidgetState extends State<ShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curvedAnimation;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_curvedAnimation);
  }

  void shake() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        final double progress = _animation.value;
        final double offset =
            sin(progress * AppDimensions.shakeCycles * 2 * pi) *
            (1 - progress) *
            widget.deltaX;

        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: widget.child,
    );
  }
}
