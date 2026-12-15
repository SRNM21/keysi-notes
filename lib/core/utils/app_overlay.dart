import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';

class AppOverlay {
  AppOverlay._();

  static OverlayEntry? _backdropEntry;
  static OverlayEntry? _foregroundEntry;

  static bool get isShowing =>
      _backdropEntry != null || _foregroundEntry != null;

  static void show(
    BuildContext context, {
    required Widget foreground,
    VoidCallback? onBackdropTap,
    Color? backdropColor,
  }) {
    if (isShowing) return;

    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final Color resolvedBackdrop = backdropColor ?? context.colors.scrim;

    _backdropEntry = OverlayEntry(
      builder: (_) {
        final Widget child = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onBackdropTap,
          child: Container(color: resolvedBackdrop),
        );

        return Positioned.fill(child: child);
      },
    );

    _foregroundEntry = OverlayEntry(
      builder: (_) => Positioned.fill(child: foreground),
    );

    overlay.insertAll(<OverlayEntry>[_backdropEntry!, _foregroundEntry!]);
  }

  static void hide() {
    _foregroundEntry?.remove();
    _foregroundEntry?.dispose();
    _foregroundEntry = null;

    _backdropEntry?.remove();
    _backdropEntry?.dispose();
    _backdropEntry = null;
  }
}
