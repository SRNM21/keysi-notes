import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class RestoreConfirmationDialog extends StatelessWidget {
  final String fileName;

  const RestoreConfirmationDialog({super.key, required this.fileName});

  static Future<bool?> show(BuildContext context, {required String fileName}) {
    return KeysiConfirmationDialog.show(
      context: context,
      icon: LucideIcons.databaseBackup600,
      title: AppStrings.restoreConfirmTitle,
      message: AppStrings.restoreConfirmMessage(fileName),
      confirmLabel: AppStrings.restoreConfirmAction,
      confirmVariant: KButtonVariant.destructiveSolid,
      confirmButtonKey: const ValueKey<String>(
        AppStrings.restoreConfirmButtonKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeysiConfirmationDialog(
      icon: LucideIcons.databaseBackup600,
      title: AppStrings.restoreConfirmTitle,
      message: AppStrings.restoreConfirmMessage(fileName),
      confirmLabel: AppStrings.restoreConfirmAction,
      confirmVariant: KButtonVariant.destructiveSolid,
      confirmButtonKey: const ValueKey<String>(
        AppStrings.restoreConfirmButtonKey,
      ),
      onCancel: () => NavigationUtils.pop(context, false),
      onConfirm: () => NavigationUtils.pop(context, true),
    );
  }
}
