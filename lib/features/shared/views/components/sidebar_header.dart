import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SidebarHeader extends StatelessWidget {
  final VoidCallback onClose;

  const SidebarHeader({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s4,
        vertical: AppStyle.s3,
      ),
      child: Row(
        spacing: AppStyle.s3,
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                AppStrings.appTitle,
                style: context.textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          KeysiIconButton(
            tooltip: AppStrings.closeTooltip,
            icon: LucideIcons.x600,
            shape: KIconButtonShape.circle,
            size: KButtonSize.small,
            iconSize: AppStyle.iconSizeSM,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
