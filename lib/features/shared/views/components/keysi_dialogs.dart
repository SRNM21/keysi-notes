import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/keysi_dialog.dart';
import 'package:keysi_notes/features/shared/types/keysi_dialog_types.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/dialog_action_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/status_icon_circle.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

export 'package:keysi_notes/features/shared/types/keysi_dialog_types.dart';

class KeysiModalHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry padding;

  const KeysiModalHeader({
    super.key,
    required this.icon,
    required this.title,
    this.iconColor,
    this.titleColor,
    this.onClose,
    this.padding = const EdgeInsets.only(bottom: AppStyle.s4),
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color resolvedTitleColor = titleColor ?? colors.primary;

    return Padding(
      padding: padding,
      child: Row(
        spacing: AppStyle.s3,
        children: <Widget>[
          KeysiIconBox(
            icon: icon,
            iconColor: iconColor ?? colors.primary,
            padding: const EdgeInsets.all(AppStyle.s2),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleLarge?.copyWith(
                  fontSize: AppStyle.fontSizeMD,
                  color: resolvedTitleColor,
                ),
              ),
            ),
          ),
          if (onClose != null)
            KeysiIconButton(
              tooltip: AppStrings.closeTooltip,
              icon: LucideIcons.x600,
              variant: KButtonVariant.secondary,
              shape: KIconButtonShape.circle,
              size: KButtonSize.extraSmall,
              padding: const EdgeInsets.all(AppStyle.s2),
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}

class KeysiModalDialog extends StatelessWidget {
  final Widget child;
  final Widget? header;
  final Widget? footer;
  final EdgeInsetsGeometry padding;

  const KeysiModalDialog({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.padding = const EdgeInsets.all(AppStyle.s5),
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[?header, child, ?footer],
      ),
    );
  }
}

class KeysiConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final KeysiDialogVariant variant;
  final Widget? actions;
  final String cancelLabel;
  final String confirmLabel;
  final KButtonVariant cancelVariant;
  final KButtonVariant? confirmVariant;
  final Key? cancelButtonKey;
  final Key? confirmButtonKey;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final EdgeInsetsGeometry padding;

  const KeysiConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.variant = KeysiDialogVariant.destructive,
    this.actions,
    this.cancelLabel = AppStrings.cancelAction,
    this.confirmLabel = AppStrings.confirmDeleteAction,
    this.cancelVariant = KButtonVariant.secondary,
    this.confirmVariant,
    this.cancelButtonKey,
    this.confirmButtonKey,
    this.onCancel,
    this.onConfirm,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppStyle.s5,
      vertical: AppStyle.s6,
    ),
  });

  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    IconData? icon,
    KeysiDialogVariant variant = KeysiDialogVariant.destructive,
    KeysiDialogPresentation presentation = KeysiDialogPresentation.dialog,
    String cancelLabel = AppStrings.cancelAction,
    String confirmLabel = AppStrings.confirmDeleteAction,
    KButtonVariant cancelVariant = KButtonVariant.secondary,
    KButtonVariant? confirmVariant,
    Key? cancelButtonKey,
    Key? confirmButtonKey,
    bool isDismissible = true,
  }) {
    Widget buildDialog(BuildContext dialogContext) {
      return KeysiConfirmationDialog(
        title: title,
        message: message,
        icon: icon,
        variant: variant,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        cancelVariant: cancelVariant,
        confirmVariant: confirmVariant,
        cancelButtonKey: cancelButtonKey,
        confirmButtonKey: confirmButtonKey,
        padding: presentation == KeysiDialogPresentation.bottomSheet
            ? const EdgeInsets.fromLTRB(
                AppStyle.s5,
                0,
                AppStyle.s5,
                AppStyle.s5,
              )
            : const EdgeInsets.symmetric(
                horizontal: AppStyle.s5,
                vertical: AppStyle.s6,
              ),
        onCancel: () => NavigationUtils.pop(dialogContext, false),
        onConfirm: () => NavigationUtils.pop(dialogContext, true),
      );
    }

    if (presentation == KeysiDialogPresentation.bottomSheet) {
      return KeysiDialog.showModalSheet<bool>(
        context: context,
        isDismissible: isDismissible,
        builder: (BuildContext sheetContext) {
          return SafeArea(
            top: false,
            child: SingleChildScrollView(child: buildDialog(sheetContext)),
          );
        },
      );
    }

    return KeysiDialog.showModalDialog<bool>(
      context: context,
      isDismissible: isDismissible,
      builder: buildDialog,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isDestructive = variant == KeysiDialogVariant.destructive;
    final IconData resolvedIcon =
        icon ??
        (isDestructive ? LucideIcons.trash2600 : LucideIcons.circleHelp600);
    final KButtonVariant resolvedConfirmVariant =
        confirmVariant ??
        (isDestructive
            ? KButtonVariant.destructiveSolid
            : KButtonVariant.primary);

    final Widget resolvedActions =
        actions ??
        DialogActionRow(
          cancelLabel: cancelLabel,
          confirmLabel: confirmLabel,
          cancelVariant: cancelVariant,
          confirmVariant: resolvedConfirmVariant,
          cancelButtonKey: cancelButtonKey,
          confirmButtonKey: confirmButtonKey,
          onCancel: onCancel ?? () => NavigationUtils.pop(context, false),
          onConfirm: onConfirm ?? () => NavigationUtils.pop(context, true),
        );

    return Padding(
      padding: padding,
      child: Column(
        spacing: AppStyle.s4,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          StatusIconCircle(
            size: AppDimensions.dialogIconSize,
            icon: resolvedIcon,
            iconSize: AppStyle.iconSizeMD,
            backgroundColor: isDestructive
                ? colors.errorContainer
                : colors.surface,
            iconColor: isDestructive ? colors.error : colors.primary,
            border: isDestructive
                ? null
                : Border.all(
                    color: colors.outline.withValues(
                      alpha: AppDimensions.alphaOutlineMuted,
                    ),
                  ),
          ),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(
                color: colors.primary,
              ),
            ),
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall,
          ),
          resolvedActions,
        ],
      ),
    );
  }
}
