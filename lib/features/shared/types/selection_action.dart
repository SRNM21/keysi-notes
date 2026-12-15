import 'package:flutter/material.dart';
import 'package:keysi_notes/features/shared/types/k_button_types.dart';

class SelectionAction {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final KButtonVariant variant;
  final String? tooltip;

  const SelectionAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = KButtonVariant.ghost,
    this.tooltip,
  });
}
