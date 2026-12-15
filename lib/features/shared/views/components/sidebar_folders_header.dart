import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_section_label.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SidebarFoldersHeader extends StatelessWidget {
  final VoidCallback onManagePressed;

  const SidebarFoldersHeader({super.key, required this.onManagePressed});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppStyle.s3),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: SidebarSectionLabel(
              title: AppStrings.foldersSectionLabel,
              padding: EdgeInsets.zero,
            ),
          ),
          KeysiButton(
            size: KButtonSize.small,
            variant: KButtonVariant.ghost,
            prefixIcon: Icon(
              LucideIcons.settings2600,
              size: AppStyle.iconSizeXS,
              color: colors.secondary,
            ),
            onPressed: onManagePressed,
            child: Text(
              AppStrings.manageAction,
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
