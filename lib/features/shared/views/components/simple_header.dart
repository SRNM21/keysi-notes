import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SimpleHeader extends StatelessWidget {
  final String? title;
  final VoidCallback? onBackButtonPressed;

  const SimpleHeader({super.key, this.title, this.onBackButtonPressed});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.simpleHeaderHeight,
      ),
      child: Center(
        heightFactor: 1,
        child: AppPageHeader(
          padding: const EdgeInsets.symmetric(horizontal: AppStyle.s5),
          leading: onBackButtonPressed == null
              ? null
              : HeaderIconButton(
                  tooltip: AppStrings.backTooltip,
                  icon: LucideIcons.arrowLeft600,
                  onPressed: onBackButtonPressed,
                ),
          title: title ?? AppStrings.appTitle,
        ),
      ),
    );
  }
}
