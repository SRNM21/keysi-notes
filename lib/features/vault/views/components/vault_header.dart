import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/app_page_header.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:keysi_notes/features/vault/bloc/vault_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VaultHeader extends StatelessWidget {
  const VaultHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      leading: HeaderIconButton(
        tooltip: AppStrings.backTooltip,
        icon: LucideIcons.arrowLeft600,
        onPressed: () {
          FocusManager.instance.primaryFocus?.unfocus();
          context.read<VaultBloc>().add(const LockVault());
          NavigationUtils.popOrGo(context, fallbackRoute: AppRoutes.home);
        },
      ),
      title: AppStrings.vaultHeaderTitle,
    );
  }
}
