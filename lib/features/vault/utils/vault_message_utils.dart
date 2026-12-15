import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';

class VaultMessageUtils {
  const VaultMessageUtils._();

  static String? resolveMessage(VaultState state) {
    if (state.enteredPin.isNotEmpty) {
      return null;
    }

    return switch (state) {
      VaultError(:final String message) => message,
      VaultTimeout(:final String message, :final int secondsRemaining) =>
        AppStrings.timeoutRemainingMessage(message, secondsRemaining),
      VaultLocked(:final String? message) => message,
      _ => null,
    };
  }
}
