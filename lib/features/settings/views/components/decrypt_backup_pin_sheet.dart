import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/features/settings/bloc/decrypt_backup_pin_cubit.dart';
import 'package:keysi_notes/features/settings/views/components/pin_sheet_body.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DecryptBackupPinSheet extends StatefulWidget {
  final Uint8List backupBytes;

  const DecryptBackupPinSheet({super.key, required this.backupBytes});

  static Future<BackupRestoreSummary?> show(
    BuildContext context, {
    required Uint8List backupBytes,
  }) {
    return KeysiSheet.show<BackupRestoreSummary>(
      context: context,
      builder: (_) => DecryptBackupPinSheet(backupBytes: backupBytes),
    );
  }

  @override
  State<DecryptBackupPinSheet> createState() => _DecryptBackupPinSheetState();
}

class _DecryptBackupPinSheetState extends State<DecryptBackupPinSheet> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  @override
  Widget build(BuildContext context) {
    return BlocLayout<DecryptBackupPinCubit, DecryptBackupPinState>(
      reuseExisting: true,
      create: (BuildContext ctx) => DecryptBackupPinCubit(
        backupService: ctx.read<BackupService>(),
        backupBytes: widget.backupBytes,
      ),
      listenWhen:
          (DecryptBackupPinState previous, DecryptBackupPinState current) =>
              previous.shakeSequence != current.shakeSequence ||
              (previous.restoredSummary == null &&
                  current.restoredSummary != null),
      listener: (BuildContext context, DecryptBackupPinState state) {
        if (state.restoredSummary != null) {
          NavigationUtils.pop(context, state.restoredSummary);
          return;
        }

        _shakeKey.currentState?.shake();
      },
      builder: (BuildContext context, DecryptBackupPinState state) {
        final DecryptBackupPinCubit cubit = context
            .read<DecryptBackupPinCubit>();

        return PinSheetBody(
          headerIcon: LucideIcons.databaseBackup600,
          headerTitle: AppStrings.settingsRestoreBackupTitle,
          title: AppStrings.enterBackupPinTitle,
          subtitle: AppStrings.enterBackupPinSubtitle,
          enteredDigits: state.enteredPin.length,
          shakeKey: _shakeKey,
          isBusy: state.isBusy,
          displayMessage: state.errorMessage,
          isKeypadEnabled: state.isKeypadEnabled,
          onDigitPressed: (String digit) => unawaited(cubit.enterDigit(digit)),
          onClear: cubit.clear,
          onBackspace: cubit.backspace,
          onClose: () => NavigationUtils.pop(context),
        );
      },
    );
  }
}
