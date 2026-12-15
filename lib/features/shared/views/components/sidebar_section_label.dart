import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class SidebarSectionLabel extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry padding;

  const SidebarSectionLabel({
    super.key,
    required this.title,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppStyle.s3,
      vertical: AppStyle.s2,
    ),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
