import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/selection_header.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:keysi_notes/features/vault/views/components/vault_header.dart';

class VaultLayout extends StatelessWidget {
  final Widget child;
  final bool isUnlocked;
  final bool isSelectionMode;
  final int selectedCount;
  final VoidCallback? onClearSelection;
  final VoidCallback? onSelectAll;
  final Widget? bottomBar;

  const VaultLayout({
    super.key,
    required this.child,
    this.isUnlocked = false,
    this.isSelectionMode = false,
    this.selectedCount = 0,
    this.onClearSelection,
    this.onSelectAll,
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    final Widget header = isUnlocked
        ? SelectionHeader(
            isSelectionMode: isSelectionMode,
            selectedCount: selectedCount,
            onClearSelection: onClearSelection ?? () {},
            onSelectAll: onSelectAll ?? () {},
            defaultHeader: const VaultHeader(),
          )
        : const SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: AppStyle.s3,
                horizontal: AppStyle.s5,
              ),
              child: VaultHeader(),
            ),
          );

    final Widget body = Column(
      children: <Widget>[
        header,
        Expanded(child: child),
      ],
    );

    return PopScope<Object?>(
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          context.read<VaultBloc>().add(const LockVault());
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.surface,
        body: bottomBar != null
            ? Stack(children: <Widget>[body, bottomBar!])
            : body,
      ),
    );
  }
}
