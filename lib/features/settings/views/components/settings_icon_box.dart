import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';

class SettingsIconBox extends StatelessWidget {
  final IconData icon;
  final bool enabled;

  const SettingsIconBox({super.key, required this.icon, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return KeysiIconBox(
      icon: icon,
      size: AppDimensions.settingsIconBoxSize,
      enabled: enabled,
    );
  }
}
