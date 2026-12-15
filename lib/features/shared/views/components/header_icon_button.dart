import 'package:flutter/material.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class HeaderIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final KButtonVariant variant;

  const HeaderIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    this.onPressed,
    this.variant = KButtonVariant.outline,
  });

  @override
  Widget build(BuildContext context) {
    return KeysiIconButton(
      tooltip: tooltip,
      icon: icon,
      onPressed: onPressed,
      variant: variant,
    );
  }
}
