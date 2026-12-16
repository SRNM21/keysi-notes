import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/update/app_update_cubit.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppUpdateCard extends StatelessWidget {
  final AppUpdateState state;
  final VoidCallback onStartUpdate;
  final VoidCallback onCancelDownload;
  final VoidCallback onInstallUpdate;
  final VoidCallback onViewReleaseNotes;

  const AppUpdateCard({
    super.key,
    required this.state,
    required this.onStartUpdate,
    required this.onCancelDownload,
    required this.onInstallUpdate,
    required this.onViewReleaseNotes,
  });

  IconData get _leadingIcon {
    return switch (state.status) {
      AppUpdateStatus.downloading => LucideIcons.download600,
      AppUpdateStatus.installing ||
      AppUpdateStatus.readyToInstall => LucideIcons.packageCheck600,
      AppUpdateStatus.permissionRequired => LucideIcons.shieldAlert600,
      AppUpdateStatus.error => LucideIcons.circleAlert600,
      AppUpdateStatus.idle ||
      AppUpdateStatus.checking ||
      AppUpdateStatus.upToDate ||
      AppUpdateStatus.available => LucideIcons.sparkles600,
    };
  }

  String get _title {
    return switch (state.status) {
      AppUpdateStatus.downloading => AppStrings.appUpdateDownloadingTitle,
      AppUpdateStatus.installing => AppStrings.appUpdateInstallingTitle,
      AppUpdateStatus.readyToInstall => AppStrings.appUpdateReadyToInstallTitle,
      AppUpdateStatus.permissionRequired =>
        AppStrings.appUpdatePermissionRequiredTitle,
      AppUpdateStatus.error => AppStrings.appUpdateErrorTitle,
      AppUpdateStatus.idle ||
      AppUpdateStatus.checking ||
      AppUpdateStatus.upToDate ||
      AppUpdateStatus.available => AppStrings.appUpdateAvailableTitle,
    };
  }

  String _subtitle(AppUpdateRelease release) {
    return switch (state.status) {
      AppUpdateStatus.downloading => state.progressLabel,
      AppUpdateStatus.installing => AppStrings.appUpdateInstallingHelperMessage,
      AppUpdateStatus.readyToInstall => AppStrings.appUpdateReadyHelperMessage,
      AppUpdateStatus.permissionRequired =>
        AppStrings.appUpdatePermissionHelperMessage,
      AppUpdateStatus.error =>
        state.errorMessage ?? AppStrings.appUpdateDownloadFailedError,
      AppUpdateStatus.idle ||
      AppUpdateStatus.checking ||
      AppUpdateStatus.upToDate ||
      AppUpdateStatus.available => AppStrings.appUpdateAvailableSubtitle(
        latestVersion: release.version,
        currentVersion: state.currentVersion,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppUpdateRelease? release = state.availableRelease;
    if (release == null) {
      return const SizedBox.shrink();
    }

    final ColorScheme colors = context.colors;
    final bool isError = state.status == AppUpdateStatus.error;
    final bool showProgress = state.isDownloading || state.isInstalling;

    return KeysiCard(
      key: const ValueKey<String>(AppStrings.settingsUpdateBannerKey),
      variant: isError
          ? KeysiCardVariant.destructive
          : KeysiCardVariant.highlighted,
      padding: const EdgeInsets.all(AppStyle.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppStyle.s4,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyle.s4,
            children: <Widget>[
              KeysiIconBox(
                icon: _leadingIcon,
                variant: isError
                    ? KeysiIconBoxVariant.destructive
                    : KeysiIconBoxVariant.secondary,
                size: AppDimensions.settingsIconBoxSize,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppStyle.s1,
                  children: <Widget>[
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppStyle.s2,
                      runSpacing: AppStyle.s1,
                      children: <Widget>[
                        Text(
                          _title,
                          style: context.textTheme.titleSmall?.copyWith(
                            color: isError
                                ? colors.onErrorContainer
                                : colors.onSurface,
                          ),
                        ),
                        KeysiBadge(
                          label: AppStrings.appUpdateVersionTag(
                            release.version,
                          ),
                          variant: isError
                              ? KeysiBadgeVariant.destructive
                              : KeysiBadgeVariant.secondary,
                        ),
                      ],
                    ),
                    Text(
                      _subtitle(release),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: isError
                            ? colors.onErrorContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showProgress)
            ClipRRect(
              borderRadius: AppStyle.borderRadiusPill,
              child: LinearProgressIndicator(
                key: const ValueKey<String>(
                  AppStrings.settingsUpdateProgressBarKey,
                ),
                minHeight: AppDimensions.appUpdateProgressBarHeight,
                value: state.isDownloading ? state.progressFraction : null,
              ),
            ),
          if (!state.isInstalling)
            _AppUpdateCardActions(
              state: state,
              release: release,
              onStartUpdate: onStartUpdate,
              onCancelDownload: onCancelDownload,
              onInstallUpdate: onInstallUpdate,
              onViewReleaseNotes: onViewReleaseNotes,
            ),
        ],
      ),
    );
  }
}

class _AppUpdateCardActions extends StatelessWidget {
  final AppUpdateState state;
  final AppUpdateRelease release;
  final VoidCallback onStartUpdate;
  final VoidCallback onCancelDownload;
  final VoidCallback onInstallUpdate;
  final VoidCallback onViewReleaseNotes;

  const _AppUpdateCardActions({
    required this.state,
    required this.release,
    required this.onStartUpdate,
    required this.onCancelDownload,
    required this.onInstallUpdate,
    required this.onViewReleaseNotes,
  });

  @override
  Widget build(BuildContext context) {
    if (state.isDownloading) {
      return KeysiButton(
        key: const ValueKey<String>(AppStrings.settingsUpdateCancelButtonKey),
        variant: KButtonVariant.outline,
        isExpanded: true,
        onPressed: onCancelDownload,
        child: const Text(AppStrings.cancelAction),
      );
    }

    final Widget primaryButton = switch (state.status) {
      AppUpdateStatus.readyToInstall => KeysiButton(
        key: const ValueKey<String>(AppStrings.settingsUpdateActionButtonKey),
        isExpanded: true,
        prefixIcon: const Icon(LucideIcons.packageCheck600),
        onPressed: onInstallUpdate,
        child: const Text(AppStrings.appUpdateInstallAction),
      ),
      AppUpdateStatus.permissionRequired => KeysiButton(
        key: const ValueKey<String>(AppStrings.settingsUpdateActionButtonKey),
        isExpanded: true,
        prefixIcon: const Icon(LucideIcons.shieldCheck600),
        onPressed: onInstallUpdate,
        child: const Text(AppStrings.appUpdateInstallAction),
      ),
      AppUpdateStatus.error => KeysiButton(
        key: const ValueKey<String>(AppStrings.settingsUpdateActionButtonKey),
        isExpanded: true,
        prefixIcon: const Icon(LucideIcons.refreshCw600),
        onPressed: state.hasDownloadedApk ? onInstallUpdate : onStartUpdate,
        child: const Text(AppStrings.appUpdateRetryAction),
      ),
      AppUpdateStatus.idle ||
      AppUpdateStatus.checking ||
      AppUpdateStatus.upToDate ||
      AppUpdateStatus.available ||
      AppUpdateStatus.downloading ||
      AppUpdateStatus.installing => KeysiButton(
        key: const ValueKey<String>(AppStrings.settingsUpdateActionButtonKey),
        isExpanded: true,
        prefixIcon: const Icon(LucideIcons.download600),
        onPressed: onStartUpdate,
        child: const Text(AppStrings.appUpdateAvailableAction),
      ),
    };

    if (!release.hasReleaseNotes) {
      return primaryButton;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppStyle.s2,
      children: <Widget>[
        primaryButton,
        KeysiButton(
          key: const ValueKey<String>(
            AppStrings.settingsUpdateReleaseNotesButtonKey,
          ),
          variant: KButtonVariant.tonal,
          size: KButtonSize.small,
          isExpanded: true,
          onPressed: onViewReleaseNotes,
          child: const Text(AppStrings.appUpdateViewReleaseNotesAction),
        ),
      ],
    );
  }
}
