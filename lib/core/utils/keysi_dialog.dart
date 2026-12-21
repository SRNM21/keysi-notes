import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class KeysiDialog {
  const KeysiDialog._();

  static Future<T?> showModalDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isDismissible = true,
    Color? backgroundColor,
    Color? borderColor,
    double? maxWidth,
  }) {
    final ColorScheme colors = context.colors;

    return showDialog<T>(
      context: context,
      barrierDismissible: isDismissible,
      barrierColor: colors.scrim,
      builder: (BuildContext dialogContext) {
        final double screenHeight = MediaQuery.sizeOf(dialogContext).height;
        final ColorScheme dialogColors = dialogContext.colors;

        return Dialog(
          backgroundColor: backgroundColor ?? dialogColors.surfaceContainerLow,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shadowColor: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppStyle.s5,
            vertical: AppStyle.s6,
          ),
          shape: AppStyle.dialogShape(
            borderColor ??
                dialogColors.outline.withValues(
                  alpha: AppDimensions.alphaOutlineStrong,
                ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth ?? AppDimensions.dialogMaxWidth,
              maxHeight: screenHeight * AppDimensions.dialogMaxHeightFraction,
            ),
            child: builder(dialogContext),
          ),
        );
      },
    );
  }

  static Future<T?> showModalSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = true,
    bool isDismissible = true,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    final ColorScheme colors = context.colors;

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: backgroundColor ?? colors.surfaceContainerLow,
      barrierColor: colors.scrim,
      elevation: 0,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      shape: AppStyle.bottomSheetShape(
        borderColor ??
            colors.outline.withValues(alpha: AppDimensions.alphaOutlineStrong),
      ),
      builder: builder,
    );
  }

  static Future<T?> showFullScreenDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isDismissible = true,
    String barrierLabel = AppStrings.closeTooltip,
    Duration transitionDuration = AppDimensions.shortAnimationDuration,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: isDismissible,
      barrierLabel: barrierLabel,
      barrierColor: context.colors.scrim,
      transitionDuration: transitionDuration,
      pageBuilder:
          (
            BuildContext dialogContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) => builder(dialogContext),
      transitionBuilder:
          (
            BuildContext dialogContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) => FadeTransition(opacity: animation, child: child),
    );
  }
}
