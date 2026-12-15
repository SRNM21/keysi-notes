import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/shake_widget.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:keysi_notes/features/vault/views/components/vault_pin_card.dart';

class LockedVaultView extends StatefulWidget {
  const LockedVaultView({super.key});

  @override
  State<LockedVaultView> createState() => _LockedVaultViewState();
}

class _LockedVaultViewState extends State<LockedVaultView> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VaultBloc, VaultState>(
      listener: (BuildContext context, VaultState state) {
        if (state is VaultError ||
            (state is VaultTimeout && state.shouldShake)) {
          _shakeKey.currentState?.shake();
        }
      },
      builder: (BuildContext context, VaultState state) {
        final VaultBloc vaultBloc = context.read<VaultBloc>();

        return Center(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppStyle.s5,
              AppStyle.s2,
              AppStyle.s5,
              AppStyle.s6,
            ),
            child: VaultPinCard(
              state: state,
              shakeKey: _shakeKey,
              onDigitPressed: (String digit) =>
                  vaultBloc.add(EnterVaultPinDigit(digit)),
              onClear: () => vaultBloc.add(const ClearVaultPin()),
              onBackspace: () => vaultBloc.add(const BackspaceVaultPin()),
            ),
          ),
        );
      },
    );
  }
}
