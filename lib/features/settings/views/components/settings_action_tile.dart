import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/settings/views/components/settings_icon_box.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsActionTile extends StatelessWidget {
  final Key? tileKey;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool isLoading;

  const SettingsActionTile({
    super.key,
    this.tileKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isEnabled = onTap != null && !isLoading;

    return KeysiListButton(
      buttonKey: tileKey,
      onTap: isEnabled ? onTap : null,
      minHeight: AppDimensions.settingsMinTileHeight,
      borderRadius: BorderRadius.zero,
      padding: const EdgeInsets.all(AppStyle.s4),
      leading: SettingsIconBox(icon: icon, enabled: isEnabled),
      title: title,
      subtitle: subtitle,
      trailing: isLoading
          ? const SizedBox(
              width: AppDimensions.loadingIndicatorSmallSize,
              height: AppDimensions.loadingIndicatorSmallSize,
              child: CircularProgressIndicator(
                strokeWidth: AppDimensions.loadingIndicatorStrokeWidth,
              ),
            )
          : ExcludeSemantics(
              child: Icon(
                LucideIcons.chevronRight600,
                size: AppStyle.iconSizeSM,
                color: colors.secondary,
              ),
            ),
    );
  }
}
