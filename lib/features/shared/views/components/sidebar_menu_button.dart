import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SidebarMenuButton extends StatelessWidget {
  const SidebarMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return HeaderIconButton(
      tooltip: AppStrings.sidebarTooltip,
      icon: LucideIcons.menu600,
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        Scaffold.of(context).openDrawer();
      },
    );
  }
}
