import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CreateNoteFab extends StatelessWidget {
  final bool visible;
  final VoidCallback onPressed;

  const CreateNoteFab({
    super.key,
    required this.visible,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final BorderRadius borderRadius = AppStyle.borderRadiusXXXL;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedScale(
        scale: visible ? 1 : 0,
        duration: AppDimensions.animationDuration,
        curve: AppDimensions.defaultAnimationCurve,
        alignment: Alignment.bottomRight,
        child: SafeArea(
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(AppStyle.s5),
              child: Tooltip(
                message: AppStrings.newNoteTooltip,
                child: Semantics(
                  button: true,
                  label: AppStrings.newNoteTooltip,
                  child: SizedBox(
                    width: AppDimensions.fabSize,
                    height: AppDimensions.fabSize,
                    child: Material(
                      key: const Key(AppStrings.createNoteFabKey),
                      color: colors.secondary,
                      surfaceTintColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: borderRadius,
                        side: BorderSide(
                          color: colors.secondary,
                          width: AppDimensions.borderWidthCard,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onPressed,
                        borderRadius: borderRadius,
                        child: Center(
                          child: Icon(
                            LucideIcons.plus600,
                            color: colors.onSecondary,
                            size: AppStyle.iconSizeMD,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
