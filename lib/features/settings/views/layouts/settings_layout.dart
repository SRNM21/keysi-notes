import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/core/update/app_update_cubit.dart';
import 'package:keysi_notes/features/settings/bloc/settings_bloc.dart';
import 'package:keysi_notes/features/settings/views/components/app_update_card.dart';
import 'package:keysi_notes/features/settings/views/components/settings_action_tile.dart';
import 'package:keysi_notes/features/settings/views/components/settings_header.dart';
import 'package:keysi_notes/features/settings/views/components/settings_section_card.dart';
import 'package:keysi_notes/features/settings/views/components/settings_section_header.dart';
import 'package:keysi_notes/features/settings/views/components/theme_setting_card.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/layouts/app_sidebar_drawer.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsLayout extends StatelessWidget {
  final SettingsLoaded state;
  final AppUpdateState updateState;
  final ValueChanged<AppThemeMode> onThemeModeSelected;
  final VoidCallback onEditTimeZone;
  final VoidCallback onEditPin;
  final VoidCallback onCreateBackup;
  final VoidCallback onRestoreBackup;
  final VoidCallback onOpenAbout;
  final VoidCallback onCheckForUpdates;
  final VoidCallback onStartUpdate;
  final VoidCallback onCancelUpdateDownload;
  final VoidCallback onInstallUpdate;
  final VoidCallback onViewReleaseNotes;

  const SettingsLayout({
    super.key,
    required this.state,
    required this.updateState,
    required this.onThemeModeSelected,
    required this.onEditTimeZone,
    required this.onEditPin,
    required this.onCreateBackup,
    required this.onRestoreBackup,
    required this.onOpenAbout,
    required this.onCheckForUpdates,
    required this.onStartUpdate,
    required this.onCancelUpdateDownload,
    required this.onInstallUpdate,
    required this.onViewReleaseNotes,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      onDrawerChanged: (bool isOpened) {
        if (isOpened) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      drawer: AppSidebarDrawer(
        onFolderSelected: (String? folderId) {
          context.go(AppRoutes.homeWithFolder(folderId));
        },
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const SettingsHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppStyle.s5,
                  AppStyle.s2,
                  AppStyle.s5,
                  AppStyle.s8,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.settingsMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (updateState.showUpdateCard) ...<Widget>[
                          const SettingsSectionHeader(
                            title: AppStrings.settingsUpdateSectionLabel,
                          ),
                          AppUpdateCard(
                            state: updateState,
                            onStartUpdate: onStartUpdate,
                            onCancelDownload: onCancelUpdateDownload,
                            onInstallUpdate: onInstallUpdate,
                            onViewReleaseNotes: onViewReleaseNotes,
                          ),
                          const SizedBox(height: AppStyle.s6),
                        ],
                        const SettingsSectionHeader(
                          title: AppStrings.settingsAppearanceSectionLabel,
                        ),
                        ThemeSettingCard(
                          selectedThemeMode: state.themeMode,
                          onThemeModeSelected: onThemeModeSelected,
                        ),
                        const SizedBox(height: AppStyle.s6),
                        const SettingsSectionHeader(
                          title: AppStrings.settingsGeneralSectionLabel,
                        ),
                        SettingsSectionCard(
                          child: SettingsActionTile(
                            tileKey: const ValueKey<String>(
                              AppStrings.settingsTimeZoneTileKey,
                            ),
                            icon: LucideIcons.globe600,
                            title: AppStrings.settingsTimeZoneTitle,
                            subtitle: state.timeZoneSummary,
                            onTap: onEditTimeZone,
                          ),
                        ),
                        const SizedBox(height: AppStyle.s6),
                        const SettingsSectionHeader(
                          title: AppStrings.settingsSecuritySectionLabel,
                        ),
                        SettingsSectionCard(
                          child: SettingsActionTile(
                            tileKey: const ValueKey<String>(
                              AppStrings.settingsPinTileKey,
                            ),
                            icon: LucideIcons.keyRound600,
                            title: AppStrings.settingsVaultPinTitle,
                            subtitle: AppStrings.settingsVaultPinSubtitle,
                            onTap: onEditPin,
                          ),
                        ),
                        const SizedBox(height: AppStyle.s6),
                        const SettingsSectionHeader(
                          title: AppStrings.settingsDataSectionLabel,
                        ),
                        SettingsSectionCard(
                          child: Column(
                            children: <Widget>[
                              SettingsActionTile(
                                tileKey: const ValueKey<String>(
                                  AppStrings.settingsCreateBackupTileKey,
                                ),
                                icon: LucideIcons.hardDriveDownload600,
                                title: AppStrings.settingsCreateBackupTitle,
                                subtitle:
                                    AppStrings.settingsCreateBackupSubtitle,
                                isLoading: state.isBackingUp,
                                onTap: state.isBusy ? null : onCreateBackup,
                              ),
                              const KeysiDivider(),
                              SettingsActionTile(
                                tileKey: const ValueKey<String>(
                                  AppStrings.settingsRestoreBackupTileKey,
                                ),
                                icon: LucideIcons.hardDriveUpload600,
                                title: AppStrings.settingsRestoreBackupTitle,
                                subtitle:
                                    AppStrings.settingsRestoreBackupSubtitle,
                                isLoading: state.isRestoring,
                                onTap: state.isBusy ? null : onRestoreBackup,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppStyle.s6),
                        const SettingsSectionHeader(
                          title: AppStrings.settingsAboutSectionLabel,
                        ),
                        SettingsSectionCard(
                          child: Column(
                            children: <Widget>[
                              SettingsActionTile(
                                tileKey: const ValueKey<String>(
                                  AppStrings.settingsAboutTileKey,
                                ),
                                icon: LucideIcons.heart600,
                                title: AppStrings.settingsAboutTitle,
                                subtitle: state.aboutSubtitle,
                                onTap: onOpenAbout,
                              ),
                              const KeysiDivider(),
                              SettingsActionTile(
                                tileKey: const ValueKey<String>(
                                  AppStrings.settingsCheckUpdatesTileKey,
                                ),
                                icon: LucideIcons.refreshCw600,
                                title: AppStrings.settingsCheckForUpdatesTitle,
                                subtitle: updateState.checkTileSubtitle,
                                isLoading: updateState.isChecking,
                                onTap: updateState.isBusy
                                    ? null
                                    : onCheckForUpdates,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
