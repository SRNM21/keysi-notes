import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/pin_entry_section.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';
import 'package:keysi_notes/features/shared/views/components/status_icon_circle.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:keysi_notes/features/vault/utils/vault_message_utils.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VaultPinCard extends StatelessWidget {
  final VaultState state;
  final GlobalKey<ShakeWidgetState> shakeKey;
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const VaultPinCard({
    super.key,
    required this.state,
    required this.shakeKey,
    required this.onDigitPressed,
    required this.onClear,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String? displayMessage = VaultMessageUtils.resolveMessage(state);

    return KeysiCard(
      variant: KeysiCardVariant.elevated,
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.vaultCardMaxWidth,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s6,
        vertical: AppStyle.s7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          StatusIconCircle(
            padding: const EdgeInsets.all(AppDimensions.spacingSnug),
            icon: LucideIcons.folderLock600,
            iconSize: AppStyle.iconSizeLG,
            backgroundColor: colors.surface,
            iconColor: colors.primary,
            border: Border.all(
              color: colors.outline.withValues(
                alpha: AppDimensions.alphaOutlineFocus,
              ),
              width: AppDimensions.borderWidthCard,
            ),
          ),
          const SizedBox(height: AppStyle.s4),
          Text(
            AppStrings.vaultHeaderTitle,
            style: context.textTheme.titleLarge?.copyWith(
              color: colors.primary,
            ),
          ),
          const SizedBox(height: AppStyle.s2),
          Text(
            AppStrings.vaultPinPrompt,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppStyle.s5),
          PinEntrySection(
            enteredDigits: state.enteredPin.length,
            shakeKey: shakeKey,
            isBusy: state is VaultUnlockAttempt,
            message: displayMessage,
            isKeypadEnabled: state.isKeypadEnabled,
            onDigitPressed: onDigitPressed,
            onClear: onClear,
            onBackspace: onBackspace,
          ),
        ],
      ),
    );
  }
}
