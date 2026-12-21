import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/pin_entry_section.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';

class PinSheetBody extends StatelessWidget {
  final IconData headerIcon;
  final String headerTitle;
  final String title;
  final String subtitle;
  final int enteredDigits;
  final GlobalKey<ShakeWidgetState> shakeKey;
  final bool isBusy;
  final String? displayMessage;
  final bool isKeypadEnabled;
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onClose;
  final Widget? stepIndicator;
  final Widget? footerAction;

  const PinSheetBody({
    super.key,
    required this.headerIcon,
    required this.headerTitle,
    required this.title,
    required this.subtitle,
    required this.enteredDigits,
    required this.shakeKey,
    required this.isBusy,
    required this.displayMessage,
    required this.isKeypadEnabled,
    required this.onDigitPressed,
    required this.onClear,
    required this.onBackspace,
    required this.onClose,
    this.stepIndicator,
    this.footerAction,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiSheet(
      avoidKeyboard: false,
      maxWidth: AppDimensions.vaultCardMaxWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          KeysiModalHeader(
            icon: headerIcon,
            title: headerTitle,
            onClose: onClose,
          ),
          if (stepIndicator != null) ...<Widget>[
            stepIndicator!,
            const SizedBox(height: AppStyle.s4),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium?.copyWith(
              color: colors.primary,
            ),
          ),
          const SizedBox(height: AppStyle.s2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppStyle.s5),
          PinEntrySection(
            enteredDigits: enteredDigits,
            shakeKey: shakeKey,
            isBusy: isBusy,
            message: displayMessage,
            isKeypadEnabled: isKeypadEnabled,
            onDigitPressed: onDigitPressed,
            onClear: onClear,
            onBackspace: onBackspace,
          ),
          if (footerAction != null) ...<Widget>[
            const SizedBox(height: AppStyle.s2),
            footerAction!,
          ],
        ],
      ),
    );
  }
}
