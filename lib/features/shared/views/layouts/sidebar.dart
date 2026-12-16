import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_routes.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_folders_header.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_header.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_nav_item.dart';
import 'package:keysi_notes/features/shared/views/components/sidebar_section_label.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class Sidebar extends StatelessWidget {
  final List<Folder> folders;
  final ValueChanged<String?> onFolderSelected;
  final bool hasAvailableUpdate;

  const Sidebar({
    super.key,
    required this.folders,
    required this.onFolderSelected,
    this.hasAvailableUpdate = false,
  });

  void _closeDrawer(BuildContext context) {
    Scaffold.maybeOf(context)?.closeDrawer();
  }

  void _navigateTo(BuildContext context, String route) {
    _closeDrawer(context);
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Uri currentUri = GoRouterState.of(context).uri;
    final String currentPath = currentUri.path;
    final String? currentFolderId =
        currentUri.queryParameters[AppRoutes.folderQueryParam];

    return Drawer(
      width: AppDimensions.sidebarWidth,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            SidebarHeader(onClose: () => _closeDrawer(context)),
            const KeysiDivider(alpha: AppDimensions.alphaOutlineMuted),
            Expanded(
              child: Material(
                color: colors.surfaceContainerLow,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppStyle.s3,
                    vertical: AppStyle.s4,
                  ),
                  children: <Widget>[
                    const SidebarSectionLabel(
                      title: AppStrings.mainViewsSectionLabel,
                    ),
                    SidebarNavItem(
                      leadingIcon: LucideIcons.notebookText600,
                      title: AppStrings.sidebarNotesTitle,
                      isActive:
                          currentPath == AppRoutes.home &&
                          currentFolderId == null,
                      onTap: () => _navigateTo(context, AppRoutes.home),
                    ),
                    SidebarNavItem(
                      leadingIcon: LucideIcons.lockKeyhole600,
                      title: AppStrings.sidebarVaultTitle,
                      isActive: currentPath == AppRoutes.vault,
                      onTap: () => _navigateTo(context, AppRoutes.vault),
                    ),
                    SidebarNavItem(
                      leadingIcon: LucideIcons.calendarClock600,
                      title: AppStrings.sidebarCalendarTitle,
                      isActive: currentPath == AppRoutes.calendar,
                      onTap: () => _navigateTo(context, AppRoutes.calendar),
                    ),
                    const SizedBox(height: AppStyle.s5),
                    SidebarFoldersHeader(
                      onManagePressed: () {
                        _closeDrawer(context);
                        context.push(AppRoutes.folders);
                      },
                    ),
                    const SizedBox(height: AppStyle.s2),
                    SidebarNavItem(
                      leadingIcon: LucideIcons.folder600,
                      title: AppStrings.allFoldersLabel,
                      isActive: false,
                      onTap: () {
                        _closeDrawer(context);
                        onFolderSelected(null);
                      },
                    ),
                    ...folders.map(
                      (Folder folder) => SidebarNavItem(
                        leadingIcon: LucideIcons.folder600,
                        title: folder.name,
                        trailingIcon: folder.isPinned
                            ? LucideIcons.pin600
                            : null,
                        isActive:
                            currentPath == AppRoutes.home &&
                            currentFolderId == folder.id,
                        onTap: () {
                          _closeDrawer(context);
                          onFolderSelected(folder.id);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const KeysiDivider(alpha: AppDimensions.alphaOutlineMuted),
            Material(
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppStyle.s3,
                  vertical: AppStyle.s2,
                ),
                child: SidebarNavItem(
                  leadingIcon: LucideIcons.settings600,
                  title: AppStrings.sidebarSettingsTitle,
                  trailing: hasAvailableUpdate
                      ? const KeysiBadge(
                          key: ValueKey<String>(
                            AppStrings.sidebarSettingsUpdateBadgeKey,
                          ),
                          label: AppStrings.appUpdateSidebarBadgeLabel,
                          variant: KeysiBadgeVariant.secondary,
                        )
                      : null,
                  isActive: currentPath == AppRoutes.settings,
                  onTap: () => _navigateTo(context, AppRoutes.settings),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
