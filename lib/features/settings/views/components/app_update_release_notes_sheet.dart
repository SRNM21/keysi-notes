import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/contracts/app_update_service.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppUpdateReleaseNotesSheet extends StatelessWidget {
  final AppUpdateRelease release;

  const AppUpdateReleaseNotesSheet({super.key, required this.release});

  static Future<void> show(
    BuildContext context, {
    required AppUpdateRelease release,
  }) {
    return KeysiSheet.show<void>(
      context: context,
      builder: (_) => AppUpdateReleaseNotesSheet(release: release),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return KeysiSheet(
      maxHeightFraction: AppDimensions.sheetMaxHeightFraction,
      maxWidth: AppDimensions.settingsMaxWidth,
      header: KeysiModalHeader(
        icon: LucideIcons.sparkles600,
        title: AppStrings.appUpdateReleaseNotesTitle,
        onClose: () => NavigationUtils.pop(context),
      ),
      footer: Padding(
        padding: const EdgeInsets.only(top: AppStyle.s4),
        child: KeysiButton(
          isExpanded: true,
          onPressed: () => NavigationUtils.pop(context),
          child: const Text(AppStrings.doneAction),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppStyle.s3,
        children: <Widget>[
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppStyle.s2,
            runSpacing: AppStyle.s1,
            children: <Widget>[
              KeysiBadge(
                label: AppStrings.appUpdateVersionTag(release.version),
                variant: KeysiBadgeVariant.secondary,
              ),
              if (release.releaseName != release.tagName)
                Text(
                  release.releaseName,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
            ],
          ),
          Text(
            release.releaseNotes,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
