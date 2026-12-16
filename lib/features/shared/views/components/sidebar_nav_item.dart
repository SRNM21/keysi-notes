import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class SidebarNavItem extends StatelessWidget {
  final IconData leadingIcon;
  final String title;
  final IconData? trailingIcon;
  final Widget? trailing;
  final bool isActive;
  final VoidCallback onTap;

  const SidebarNavItem({
    super.key,
    required this.leadingIcon,
    required this.title,
    this.trailingIcon,
    this.trailing,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiListButton(
      margin: const EdgeInsets.symmetric(
        horizontal: AppStyle.s2,
        vertical: AppStyle.s1,
      ),
      isSelected: isActive,
      leading: ExcludeSemantics(
        child: Icon(
          leadingIcon,
          size: AppStyle.iconSizeSM,
          color: isActive ? colors.primary : colors.secondary,
        ),
      ),
      title: title,
      trailing:
          trailing ??
          (trailingIcon == null
              ? null
              : ExcludeSemantics(
                  child: Icon(
                    trailingIcon,
                    size: AppStyle.iconSizeXS,
                    color: isActive ? colors.primary : colors.tertiary,
                  ),
                )),
      onTap: onTap,
    );
  }
}
