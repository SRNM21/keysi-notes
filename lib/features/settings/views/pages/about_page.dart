import 'dart:async';

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/app/package_app_info_service.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';
import 'package:keysi_notes/core/utils/external_url_launcher.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/settings/bloc/about_cubit.dart';
import 'package:keysi_notes/features/settings/views/layouts/about_layout.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class AboutPage extends StatelessWidget {
  final UrlLauncherCallback? urlLauncher;
  final AppInfoService? appInfoService;

  const AboutPage({super.key, this.urlLauncher, this.appInfoService});

  Future<void> _handleOpenPortfolio() async {
    final bool launched = await ExternalUrlLauncher.openInBrowser(
      AppStrings.aboutPortfolioHref,
      launcher: urlLauncher,
    );

    if (!launched) {
      Messenger.showSnackBar(
        content: const Flexible(
          child: Text(AppStrings.aboutPortfolioLaunchErrorMessage),
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocLayout<AboutCubit, AboutState>(
      reuseExisting: true,
      create: (BuildContext ctx) {
        final AppInfoService service =
            appInfoService ??
            ctx.readOrNull<AppInfoService>() ??
            PackageAppInfoService();
        final AboutCubit cubit = AboutCubit(appInfoService: service);
        if (service.cachedVersionInfo == null) {
          unawaited(cubit.loadVersionInfo());
        }
        return cubit;
      },
      builder: (BuildContext context, AboutState state) {
        final String versionLabel = switch (state) {
          AboutLoaded(:final String versionLabel) => versionLabel,
        };

        return AboutLayout(
          versionLabel: versionLabel,
          onBack: () => NavigationUtils.popOrGo(
            context,
            fallbackRoute: AppRoutes.settings,
          ),
          onOpenPortfolio: () => unawaited(_handleOpenPortfolio()),
        );
      },
    );
  }
}
