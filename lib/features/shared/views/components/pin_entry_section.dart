import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/error_banner.dart';
import 'package:keysi_notes/features/shared/views/components/numeric_keypad.dart';
import 'package:keysi_notes/features/shared/views/components/pin_input.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';

class PinStatusFeedback extends StatelessWidget {
  final bool isBusy;
  final String? message;

  const PinStatusFeedback({
    super.key,
    required this.isBusy,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppDimensions.shortAnimationDuration,
      curve: AppDimensions.defaultAnimationCurve,
      child: isBusy
          ? const Padding(
              padding: EdgeInsets.only(top: AppStyle.s4),
              child: SizedBox(
                width: AppDimensions.loadingIndicatorSmallSize,
                height: AppDimensions.loadingIndicatorSmallSize,
                child: CircularProgressIndicator(
                  strokeWidth: AppDimensions.loadingIndicatorStrokeWidth,
                ),
              ),
            )
          : message != null
          ? Padding(
              padding: const EdgeInsets.only(top: AppStyle.s4),
              child: ErrorBanner(message: message!),
            )
          : const SizedBox.shrink(),
    );
  }
}

class PinEntrySection extends StatelessWidget {
  final int enteredDigits;
  final GlobalKey<ShakeWidgetState> shakeKey;
  final bool isBusy;
  final String? message;
  final bool isKeypadEnabled;
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const PinEntrySection({
    super.key,
    required this.enteredDigits,
    required this.shakeKey,
    required this.isBusy,
    required this.message,
    required this.isKeypadEnabled,
    required this.onDigitPressed,
    required this.onClear,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShakeWidget(
          key: shakeKey,
          child: PinInput(
            length: SecurityConfig.pinLength,
            enteredDigits: enteredDigits,
          ),
        ),
        PinStatusFeedback(isBusy: isBusy, message: message),
        const SizedBox(height: AppStyle.s5),
        NumericKeypad(
          enabled: isKeypadEnabled,
          onDigitPressed: onDigitPressed,
          onClear: onClear,
          onBackspace: onBackspace,
        ),
      ],
    );
  }
}
