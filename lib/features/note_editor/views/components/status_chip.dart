import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';

class StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const StatusChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return KeysiBadge(
      icon: icon,
      label: label,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingCozy,
        vertical: AppStyle.s2,
      ),
    );
  }
}
