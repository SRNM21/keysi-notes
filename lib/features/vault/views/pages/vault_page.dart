import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/note_repository.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:keysi_notes/features/vault/views/layouts/locked_vault_view.dart';
import 'package:keysi_notes/features/vault/views/layouts/unlocked_vault_view.dart';
import 'package:keysi_notes/features/vault/views/layouts/vault_layout.dart';

class VaultPage extends StatelessWidget {
  const VaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocLayout<VaultBloc, VaultState>(
      reuseExisting: true,
      create: (BuildContext ctx) => VaultBloc(
        appSettingRepository: ctx.read<AppSettingRepository>(),
        noteRepository: ctx.read<NoteRepository>(),
      ),
      listenWhen: (VaultState previous, VaultState current) {
        if (current is! VaultUnlocked) {
          return false;
        }
        final int previousVersion = previous is VaultUnlocked
            ? previous.publicSyncVersion
            : 0;
        return current.publicSyncVersion > previousVersion;
      },
      listener: (BuildContext context, VaultState state) {
        final NotesBloc? notesBloc = context.readOrNull<NotesBloc>();
        if (notesBloc != null && !notesBloc.isClosed) {
          notesBloc.add(const LoadNotes());
        }

        final FoldersBloc? foldersBloc = context.readOrNull<FoldersBloc>();
        if (foldersBloc != null && !foldersBloc.isClosed) {
          foldersBloc.add(const LoadFolders());
        }
      },
      buildWhen: (VaultState previous, VaultState current) =>
          previous is VaultUnlocked || current is VaultUnlocked,
      builder: (BuildContext context, VaultState state) {
        return _VaultLifecycleGuard(
          child: state is VaultUnlocked
              ? UnlockedVaultView(state: state)
              : const VaultLayout(child: LockedVaultView()),
        );
      },
    );
  }
}

class _VaultLifecycleGuard extends StatefulWidget {
  final Widget child;

  const _VaultLifecycleGuard({required this.child});

  @override
  State<_VaultLifecycleGuard> createState() => _VaultLifecycleGuardState();
}

class _VaultLifecycleGuardState extends State<_VaultLifecycleGuard> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onHide: _lockIfUnlocked,
      onPause: _lockIfUnlocked,
    );
  }

  void _lockIfUnlocked() {
    if (!mounted) {
      return;
    }
    final VaultBloc? bloc = context.readOrNull<VaultBloc>();
    if (bloc != null && !bloc.isClosed && bloc.state is VaultUnlocked) {
      bloc.add(const LockVault());
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
