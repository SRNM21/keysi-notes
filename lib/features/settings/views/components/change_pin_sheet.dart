import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/features/settings/bloc/change_pin_cubit.dart';
import 'package:keysi_notes/features/settings/views/components/pin_sheet_body.dart';
import 'package:keysi_notes/features/settings/views/components/pin_step_indicator.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ChangePinSheet extends StatefulWidget {
  const ChangePinSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return KeysiSheet.show<bool>(
      context: context,
      builder: (_) => const ChangePinSheet(),
    );
  }

  @override
  State<ChangePinSheet> createState() => _ChangePinSheetState();
}

class _ChangePinSheetState extends State<ChangePinSheet> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  @override
  Widget build(BuildContext context) {
    return BlocLayout<ChangePinCubit, ChangePinState>(
      reuseExisting: true,
      create: (BuildContext ctx) => ChangePinCubit(
        appSettingRepository: ctx.read<AppSettingRepository>(),
      ),
      listenWhen: (ChangePinState previous, ChangePinState current) =>
          previous.shakeSequence != current.shakeSequence ||
          (!previous.isCompleted && current.isCompleted),
      listener: (BuildContext context, ChangePinState state) {
        if (state.isCompleted) {
          NavigationUtils.pop(context, true);
          return;
        }

        _shakeKey.currentState?.shake();
      },
      builder: (BuildContext context, ChangePinState state) {
        final ChangePinCubit cubit = context.read<ChangePinCubit>();

        return PinSheetBody(
          headerIcon: LucideIcons.keyRound600,
          headerTitle: AppStrings.changePinSheetTitle,
          title: state.title,
          subtitle: state.subtitle,
          enteredDigits: state.enteredPin.length,
          shakeKey: _shakeKey,
          isBusy: state.isBusy,
          displayMessage: state.displayMessage,
          isKeypadEnabled: state.isKeypadEnabled,
          onDigitPressed: (String digit) => unawaited(cubit.enterDigit(digit)),
          onClear: cubit.clear,
          onBackspace: cubit.backspace,
          onClose: () => NavigationUtils.pop(context),
          stepIndicator: PinStepIndicator(
            totalSteps: AppDimensions.changePinStepCount,
            currentStep: state.step.index,
          ),
          footerAction: state.canStartOver
              ? KeysiButton(
                  key: const ValueKey<String>(AppStrings.changePinStartOverKey),
                  variant: KButtonVariant.ghost,
                  size: KButtonSize.small,
                  onPressed: cubit.restartNewPin,
                  child: const Text(AppStrings.startOverAction),
                )
              : null,
        );
      },
    );
  }
}
