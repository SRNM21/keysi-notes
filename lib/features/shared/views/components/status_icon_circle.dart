import 'package:flutter/material.dart';

class StatusIconCircle extends StatelessWidget {
  final double? size;
  final IconData icon;
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final BoxBorder? border;
  final EdgeInsetsGeometry? padding;

  const StatusIconCircle({
    super.key,
    this.size,
    required this.icon,
    required this.iconSize,
    required this.backgroundColor,
    required this.iconColor,
    this.border,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: padding == null ? size : null,
        height: padding == null ? size : null,
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: border,
        ),
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
  }
}
