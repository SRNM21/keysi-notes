import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CalendarHeader extends StatelessWidget {
  const CalendarHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s5,
        vertical: AppStyle.s3,
      ),
      leading: HeaderIconButton(
        tooltip: AppStrings.sidebarTooltip,
        icon: LucideIcons.menu600,
        onPressed: () {
          FocusManager.instance.primaryFocus?.unfocus();
          Scaffold.of(context).openDrawer();
        },
      ),
      title: Config.calendarHeaderTitle,
    );
  }
}
