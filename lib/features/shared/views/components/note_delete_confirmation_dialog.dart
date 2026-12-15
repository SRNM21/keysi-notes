import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final int count;
  final String itemLabel;
  final VoidCallback? onConfirm;

  const DeleteConfirmationDialog({
    super.key,
    required this.count,
    this.itemLabel = AppStrings.noteSingular,
    this.onConfirm,
  });

  static Future<bool?> show({
    required BuildContext context,
    required int count,
    String itemLabel = AppStrings.noteSingular,
    Key? confirmButtonKey,
  }) {
    return KeysiConfirmationDialog.show(
      context: context,
      title: AppStrings.deleteConfirmationTitle(count.pluralize(itemLabel)),
      message: AppStrings.permanentDeleteWarning,
      confirmVariant: KButtonVariant.destructiveSolid,
      cancelButtonKey: const ValueKey<String>(
        AppStrings.cancelConfirmationButtonKey,
      ),
      confirmButtonKey:
          confirmButtonKey ??
          const ValueKey<String>(AppStrings.confirmDialogButtonKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeysiConfirmationDialog(
      title: AppStrings.deleteConfirmationTitle(count.pluralize(itemLabel)),
      message: AppStrings.permanentDeleteWarning,
      confirmVariant: KButtonVariant.destructiveSolid,
      cancelButtonKey: const ValueKey<String>(
        AppStrings.cancelConfirmationButtonKey,
      ),
      confirmButtonKey: const ValueKey<String>(
        AppStrings.confirmDialogButtonKey,
      ),
      onCancel: () => NavigationUtils.pop(context, false),
      onConfirm: () {
        onConfirm?.call();
        NavigationUtils.pop(context, true);
      },
    );
  }
}
