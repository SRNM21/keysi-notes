import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_menu_button.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPageHeader(
      padding: EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s3,
      ),
      leading: SidebarMenuButton(),
      title: AppStrings.settingsHeaderTitle,
    );
  }
}
