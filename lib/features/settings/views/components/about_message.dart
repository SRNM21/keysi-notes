import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class AboutMessage extends StatelessWidget {
  const AboutMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppStyle.s2),
      child: Column(
        spacing: AppStyle.s3,
        children: <Widget>[
          Text(
            AppStrings.appTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(color: colors.primary),
          ),
          Text(
            AppStrings.aboutMessageParagraph,
            textAlign: TextAlign.justify,
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
          ),
        ],
      ),
    );
  }
}
