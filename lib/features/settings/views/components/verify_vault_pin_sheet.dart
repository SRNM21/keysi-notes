import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/features/settings/bloc/verify_vault_pin_cubit.dart';
import 'package:keysi_notes/features/settings/views/components/pin_sheet_body.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VerifyVaultPinSheet extends StatefulWidget {
  final String headerTitle;
  final String title;
  final String subtitle;

  const VerifyVaultPinSheet({
    super.key,
    required this.headerTitle,
    required this.title,
    required this.subtitle,
  });

  static Future<String?> show(
    BuildContext context, {
    required String headerTitle,
    required String title,
    required String subtitle,
  }) {
    return KeysiSheet.show<String>(
      context: context,
      builder: (_) => VerifyVaultPinSheet(
        headerTitle: headerTitle,
        title: title,
        subtitle: subtitle,
      ),
    );
  }

  @override
  State<VerifyVaultPinSheet> createState() => _VerifyVaultPinSheetState();
}

class _VerifyVaultPinSheetState extends State<VerifyVaultPinSheet> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  @override
  Widget build(BuildContext context) {
    return BlocLayout<VerifyVaultPinCubit, VerifyVaultPinState>(
      reuseExisting: true,
      create: (BuildContext ctx) => VerifyVaultPinCubit(
        appSettingRepository: ctx.read<AppSettingRepository>(),
      ),
      listenWhen: (VerifyVaultPinState previous, VerifyVaultPinState current) =>
          previous.shakeSequence != current.shakeSequence ||
          (previous.verifiedPin == null && current.verifiedPin != null),
      listener: (BuildContext context, VerifyVaultPinState state) {
        if (state.verifiedPin != null) {
          NavigationUtils.pop(context, state.verifiedPin);
          return;
        }

        _shakeKey.currentState?.shake();
      },
      builder: (BuildContext context, VerifyVaultPinState state) {
        final VerifyVaultPinCubit cubit = context.read<VerifyVaultPinCubit>();

        return PinSheetBody(
          headerIcon: LucideIcons.shieldCheck600,
          headerTitle: widget.headerTitle,
          title: widget.title,
          subtitle: widget.subtitle,
          enteredDigits: state.enteredPin.length,
          shakeKey: _shakeKey,
          isBusy: state.isBusy,
          displayMessage: state.displayMessage,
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
