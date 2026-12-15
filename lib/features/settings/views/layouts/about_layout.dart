import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/config/app_assets.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/features/settings/views/components/about_artwork.dart';
import 'package:keysi_notes/features/settings/views/components/about_footer_meta.dart';
import 'package:keysi_notes/features/settings/views/components/about_message.dart';
import 'package:keysi_notes/features/settings/views/components/about_sign_off.dart';
import 'package:keysi_notes/features/shared/views/components/simple_header.dart';

class AboutLayout extends StatelessWidget {
  final String versionLabel;
  final VoidCallback onBack;
  final VoidCallback onOpenPortfolio;

  const AboutLayout({
    super.key,
    required this.versionLabel,
    required this.onBack,
    required this.onOpenPortfolio,
  });

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = context.theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final Color backgroundColor = isDark
        ? context.colors.surface
        : context.colors.surfaceContainerLow;
    final SystemUiOverlayStyle overlayStyle = AppTheme.systemOverlayStyle(
      brightness,
    ).copyWith(systemNavigationBarColor: backgroundColor);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              SimpleHeader(
                title: AppStrings.aboutHeaderTitle,
                onBackButtonPressed: onBack,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppStyle.s8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppDimensions.settingsMaxWidth,
                      ),
                      child: Column(
                        spacing: AppStyle.s7,
                        children: <Widget>[
                          const AboutArtwork(
                            assetPath: AppAssets.mofuAbout1,
                            semanticLabel: AppStrings.aboutHeroImageSemantics,
                            maxWidth: AppDimensions.aboutHeroImageMaxWidth,
                            aspectRatio:
                                AppDimensions.aboutHeroImageAspectRatio,
                          ),
                          const AboutMessage(),
                          const AboutArtwork(
                            assetPath: AppAssets.mofuAbout2,
                            semanticLabel: AppStrings.aboutFooterImageSemantics,
                            maxWidth: AppDimensions.aboutFooterImageMaxWidth,
                            aspectRatio:
                                AppDimensions.aboutFooterImageAspectRatio,
                          ),
                          const AboutSignOff(),
                          AboutFooterMeta(
                            versionLabel: versionLabel,
                            onOpenPortfolio: onOpenPortfolio,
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
      ),
    );
  }
}
